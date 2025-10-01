//
//  AIViewModel.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Combine
import SwiftUI
import UIKit

// MARK: - AI View Model
class AIViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var recognitionResult: AIRecognitionResult?
    @Published var recognitionHistory: [AIRecognitionResult] = []
    
    // Image Processing
    @Published var selectedImage: UIImage?
    @Published var processedImage: UIImage?
    @Published var imageSource: ImageSource = .camera
    
    // Recognition Settings
    @Published var recognitionMode: RecognitionMode = .product
    @Published var autoCreateItem = true
    @Published var confidenceThreshold: Double = 0.7
    
    // Text Recognition
    @Published var extractedText = ""
    @Published var textRecognitionResult: TextRecognitionData?
    
    // Batch Processing
    @Published var batchImages: [UIImage] = []
    @Published var batchResults: [AIRecognitionResult] = []
    @Published var batchProcessingQueue: [BatchProcessingItem] = []
    @Published var batchProgress: Double = 0.0
    @Published var isBatchProcessing = false
    
    // API Call Status
    @Published var apiCallProgress: Double = 0.0
    @Published var apiCallStatus: APICallStatus = .idle
    @Published var retryCount: Int = 0
    @Published var lastAPICallTime: Date?
    @Published var apiServiceAvailable: Bool = true
    
    // MARK: - Private Properties
    private let apiService = APIService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // 内存管理优化
    private let imageCache = NSCache<NSString, UIImage>()
    private let processingQueue = DispatchQueue(label: "ai.processing.queue", qos: .userInitiated)
    private var memoryWarningObserver: NSObjectProtocol?
    
    // 网络缓存和重试机制
    private let responseCache = NSCache<NSString, NSData>()
    private lazy var urlSession: URLSession = {
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        
        // 配置URLCache
        let cache = URLCache(memoryCapacity: 50 * 1024 * 1024, diskCapacity: 200 * 1024 * 1024)
        config.urlCache = cache
        
        return URLSession(configuration: config)
    }()
    private var retryAttempts: [String: Int] = [:]
    private let maxRetryAttempts = 3
    
    // MARK: - Enums
    enum ImageSource {
        case camera
        case photoLibrary
        case document
    }
    
    enum RecognitionMode: String, CaseIterable {
        case product = "product"
        case text = "text"
        case barcode = "barcode"
        case receipt = "receipt"
        
        var displayName: String {
            switch self {
            case .product: return "商品识别"
            case .text: return "文字识别"
            case .barcode: return "条码识别"
            case .receipt: return "小票识别"
            }
        }
        
        var description: String {
            switch self {
            case .product: return "识别商品信息，包括名称、品牌、规格等"
            case .text: return "提取图片中的文字内容"
            case .barcode: return "识别条形码和二维码"
            case .receipt: return "识别购物小票，提取商品和价格信息"
            }
        }
    }
    
    enum APICallStatus: String, CaseIterable {
        case idle = "idle"
        case preparing = "preparing"
        case uploading = "uploading"
        case processing = "processing"
        case downloading = "downloading"
        case completed = "completed"
        case failed = "failed"
        case retrying = "retrying"
        
        var displayName: String {
            switch self {
            case .idle: return "待机"
            case .preparing: return "准备中"
            case .uploading: return "上传中"
            case .processing: return "处理中"
            case .downloading: return "下载中"
            case .completed: return "已完成"
            case .failed: return "失败"
            case .retrying: return "重试中"
            }
        }
        
        var showProgress: Bool {
            switch self {
            case .uploading, .processing, .downloading:
                return true
            default:
                return false
            }
        }
    }
    
    // MARK: - Computed Properties
    var hasImage: Bool {
        return selectedImage != nil
    }
    
    var canRecognize: Bool {
        return hasImage && !isLoading
    }
    
    var recentRecognitions: [AIRecognitionResult] {
        return Array(recognitionHistory.prefix(10))
    }
    
    var successfulRecognitions: [AIRecognitionResult] {
        return recognitionHistory.filter { $0.confidence >= confidenceThreshold }
    }
    
    // MARK: - Initialization
    init() {
        setupMemoryManagement()
        loadRecognitionHistory()
    }
    
    deinit {
        cleanupMemoryManagement()
    }
    
    // MARK: - Memory Management Setup
    private func setupMemoryManagement() {
        // 配置图片缓存
        imageCache.countLimit = 50 // 最多缓存50张图片
        imageCache.totalCostLimit = 50 * 1024 * 1024 // 50MB内存限制
        
        // 配置响应缓存
        responseCache.countLimit = 100 // 最多缓存100个响应
        responseCache.totalCostLimit = 100 * 1024 * 1024 // 100MB内存限制
        
        // 监听内存警告
        memoryWarningObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleMemoryWarning()
        }
    }
    
    private func cleanupMemoryManagement() {
        if let observer = memoryWarningObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        imageCache.removeAllObjects()
        responseCache.removeAllObjects()
        urlSession.invalidateAndCancel()
    }
    
    private func handleMemoryWarning() {
        // 清理缓存和批处理数据
        imageCache.removeAllObjects()
        responseCache.removeAllObjects()
        
        DispatchQueue.main.async {
            // 保留最近的图片，清理其他图片
            if self.batchImages.count > 10 {
                self.batchImages = Array(self.batchImages.prefix(10))
            }
            
            // 清理批处理队列中的图片数据 - 移除已完成的项以节省内存
            self.batchProcessingQueue = self.batchProcessingQueue.filter { item in
                item.status != .completed
            }
        }
    }
    
    // MARK: - Image Processing
    func setImage(_ image: UIImage, source: ImageSource) {
        selectedImage = image
        imageSource = source
        processedImage = nil
        recognitionResult = nil
        extractedText = ""
        textRecognitionResult = nil
        errorMessage = nil
        
        // 清理之前的缓存
        cleanupImageCache()
    }
    
    private func cleanupImageCache() {
        // 清理已处理的图片缓存，但保留最近使用的几张
        let cacheKey = NSString(string: "processed_image")
        imageCache.removeObject(forKey: cacheKey)
    }
    
    func clearImage() {
        selectedImage = nil
        processedImage = nil
        recognitionResult = nil
        extractedText = ""
        textRecognitionResult = nil
        errorMessage = nil
        
        // 清理所有相关缓存
        imageCache.removeAllObjects()
        clearResponseCache()
    }
    
    // MARK: - Network Caching and Retry
    private func generateCacheKey(for image: UIImage) -> String {
        let imageData = image.jpegData(compressionQuality: 0.8) ?? Data()
        return "\(imageData.hashValue)_\(recognitionMode.rawValue)"
    }
    
    private func getCachedResponse(for cacheKey: String) -> Data? {
        if let cachedData = responseCache.object(forKey: NSString(string: cacheKey)) {
            return Data(referencing: cachedData)
        }
        return nil
    }
    
    private func cacheResponse(_ data: Data, for cacheKey: String) {
        responseCache.setObject(NSData(data: data), forKey: NSString(string: cacheKey))
    }
    
    private func clearResponseCache() {
        responseCache.removeAllObjects()
        retryAttempts.removeAll()
    }
    
    private func shouldRetry(for cacheKey: String) -> Bool {
        let attempts = retryAttempts[cacheKey] ?? 0
        return attempts < maxRetryAttempts
    }
    
    private func incrementRetryAttempt(for cacheKey: String) {
        retryAttempts[cacheKey] = (retryAttempts[cacheKey] ?? 0) + 1
    }
    
    func preprocessImage(_ image: UIImage) -> UIImage? {
        // 图片预处理：调整大小、压缩等
        let maxSize: CGFloat = 1024
        let scale = min(maxSize / image.size.width, maxSize / image.size.height)
        
        if scale < 1.0 {
            let newSize = CGSize(
                width: image.size.width * scale,
                height: image.size.height * scale
            )
            
            // 使用更高效的图片缩放方法
            let renderer = UIGraphicsImageRenderer(size: newSize)
            return renderer.image { _ in
                image.draw(in: CGRect(origin: .zero, size: newSize))
            }
        }
        
        return image
    }
    
    // 异步图片预处理
    func preprocessImageAsync(_ image: UIImage, completion: @escaping (UIImage?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            let processedImage = self.preprocessImage(image)
            DispatchQueue.main.async {
                completion(processedImage)
            }
        }
    }
    
    // MARK: - AI Recognition
    func recognizeImage() {
        guard let image = selectedImage else {
            errorMessage = "请先选择图片"
            return
        }

        // 重置状态
        resetAPIStatus()

        isLoading = true
        errorMessage = nil
        apiCallStatus = .preparing
        lastAPICallTime = Date()

        // 使用异步图片预处理
        preprocessImageAsync(image) { [weak self] processedImage in
            guard let self = self, let processedImage = processedImage else {
                self?.errorMessage = "图片处理失败"
                self?.updateAPIStatus(.failed)
                return
            }

            DispatchQueue.main.async {
                self.processedImage = processedImage
                self.apiCallStatus = .uploading
                self.apiCallProgress = 0.2

                switch self.recognitionMode {
                case .product:
                    self.recognizeProduct(processedImage)
                case .text:
                    self.recognizeText(processedImage)
                case .barcode:
                    self.recognizeBarcode(processedImage)
                case .receipt:
                    self.recognizeReceipt(processedImage)
                }
            }
        }
    }
    
    private func recognizeProduct(_ image: UIImage) {
        errorMessage = nil
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "图片格式转换失败"
            isLoading = false
            return
        }

        // 生成缓存键
        let cacheKey = generateCacheKey(for: image)

        // 检查缓存
        if let cachedResponse = getCachedResponse(for: cacheKey),
           let cachedResult = try? JSONDecoder().decode(AIRecognitionResult.self, from: cachedResponse) {
            handleRecognitionResult(cachedResult)
            isLoading = false
            return
        }

        // 创建识别选项
        let options = AIRecognitionOptions(
            includePrice: true,
            includeExpiry: true,
            includeConsumption: true
        )
        
        // 调用API进行商品识别
        updateAPIStatus(.processing)
        
        apiService.recognizeImage(imageData, options: options)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard let self = self else { return }

                    if case .failure(let error) = completion {
                        self.handleAPIError(error, cacheKey: cacheKey)
                    } else {
                        self.updateAPIStatus(.completed)
                    }
                },
                receiveValue: { [weak self] response in
                    guard let self = self else { return }

                    self.updateAPIStatus(.downloading)

                    if response.success, let data = response.data, !data.items.isEmpty {
                        // 使用新的API响应格式，转换AIItem为AIRecognitionResult
                        let aiItem = data.items[0]
                        let result = aiItem.toAIRecognitionResult()
                        
                        // 缓存成功的结果
                        if let resultData = try? JSONEncoder().encode(result) {
                            self.cacheResponse(resultData, for: cacheKey)
                        }
                        
                        // 处理识别结果
                        self.handleRecognitionResult(result)
                        self.updateAPIStatus(.completed)
                    } else {
                        self.errorMessage = response.message ?? "识别失败"
                        self.updateAPIStatus(.failed)
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    private func recognizeText(_ image: UIImage) {
        errorMessage = nil
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "图片格式转换失败"
            isLoading = false
            return
        }
        
        // 生成缓存键
        let cacheKey = generateCacheKey(for: image)
        
        // 检查缓存
        if let cachedResponse = getCachedResponse(for: cacheKey),
           let cachedResult = try? JSONDecoder().decode(TextRecognitionData.self, from: cachedResponse) {
            textRecognitionResult = cachedResult
            extractedText = cachedResult.result.name
            isLoading = false
            return
        }
        
        // 创建识别选项
        let options = AIRecognitionOptions(
            includePrice: false,
            includeExpiry: false,
            includeConsumption: false
        )
        
        // 调用API进行文字识别
        apiService.recognizeImage(imageData, options: options)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleAPIError(error, cacheKey: cacheKey)
                    }
                },
                receiveValue: { [weak self] response in
                    guard let self = self else { return }
                    
                    if response.success, let data = response.data, let firstItem = data.items.first {
                        // 转换AIItem为AIRecognitionResult
                        let recognitionResult = firstItem.toAIRecognitionResult()

                        // 创建文字识别结果
                        let textData = TextRecognitionData(
                            result: recognitionResult,
                            confidence: recognitionResult.confidence,
                            extractedInfo: recognitionResult.extractedInfo
                        )

                        // 缓存成功的结果
                        if let resultData = try? JSONEncoder().encode(textData) {
                            self.cacheResponse(resultData, for: cacheKey)
                        }

                        // 处理识别结果
                        self.textRecognitionResult = textData
                        self.extractedText = recognitionResult.name

                        // 转换为AI识别结果以便保存历史
                        self.handleRecognitionResult(recognitionResult)
                    } else {
                        self.errorMessage = response.message ?? "文字识别失败"
                    }
                    
                    self.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
    
    private func recognizeBarcode(_ image: UIImage) {
        errorMessage = nil
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "图片格式转换失败"
            isLoading = false
            return
        }
        
        // 生成缓存键
        let cacheKey = generateCacheKey(for: image)
        
        // 检查缓存
        if let cachedResponse = getCachedResponse(for: cacheKey),
           let cachedResult = try? JSONDecoder().decode(AIRecognitionResult.self, from: cachedResponse) {
            handleRecognitionResult(cachedResult)
            isLoading = false
            return
        }
        
        // 创建条码识别选项
        let options = AIRecognitionOptions(
            includePrice: true,
            includeExpiry: true,
            includeConsumption: false
        )
        
        // 调用API进行条码识别
        apiService.recognizeImage(imageData, options: options)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleAPIError(error, cacheKey: cacheKey)
                    }
                },
                receiveValue: { [weak self] response in
                    guard let self = self else { return }
                    
                    if response.success, let data = response.data, let firstItem = data.items.first {
                        // 转换AIItem为AIRecognitionResult
                        let recognitionResult = firstItem.toAIRecognitionResult()

                        // 缓存成功的结果
                        if let resultData = try? JSONEncoder().encode(recognitionResult) {
                            self.cacheResponse(resultData, for: cacheKey)
                        }

                        // 处理识别结果
                        self.handleRecognitionResult(recognitionResult)
                    } else {
                        self.errorMessage = response.message ?? "条码识别失败"
                    }
                    
                    self.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
    
    private func recognizeReceipt(_ image: UIImage) {
        errorMessage = nil
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            errorMessage = "图片格式转换失败"
            isLoading = false
            return
        }
        
        // 生成缓存键
        let cacheKey = generateCacheKey(for: image)
        
        // 检查缓存
        if let cachedResponse = getCachedResponse(for: cacheKey),
           let cachedResult = try? JSONDecoder().decode(AIRecognitionResult.self, from: cachedResponse) {
            handleRecognitionResult(cachedResult)
            isLoading = false
            return
        }
        
        // 创建小票识别选项
        let options = AIRecognitionOptions(
            includePrice: true,
            includeExpiry: false,
            includeConsumption: false
        )
        
        // 调用API进行小票识别
        apiService.recognizeImage(imageData, options: options)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleAPIError(error, cacheKey: cacheKey)
                    }
                },
                receiveValue: { [weak self] response in
                    guard let self = self else { return }
                    
                    if response.success, let data = response.data, let firstItem = data.items.first {
                        // 转换AIItem为AIRecognitionResult
                        let recognitionResult = firstItem.toAIRecognitionResult()

                        // 缓存成功的结果
                        if let resultData = try? JSONEncoder().encode(recognitionResult) {
                            self.cacheResponse(resultData, for: cacheKey)
                        }

                        // 处理识别结果
                        self.handleRecognitionResult(recognitionResult)
                    } else {
                        self.errorMessage = response.message ?? "小票识别失败"
                    }
                    
                    self.isLoading = false
                }
            )
            .store(in: &cancellables)
    }
    
    private func handleRecognitionResult(_ result: AIRecognitionResult) {
        recognitionResult = result
        recognitionHistory.insert(result, at: 0)
        saveRecognitionHistoryWithDebounce() // 使用防抖保存
        
        // 如果开启自动创建物品且识别置信度足够高
        if autoCreateItem && result.confidence >= confidenceThreshold {
            createItemFromRecognition(result)
        }
    }
    
    // MARK: - Batch Processing
    func addImageToBatch(_ image: UIImage) {
        batchImages.append(image)
    }
    
    func removeImageFromBatch(at index: Int) {
        guard index < batchImages.count else { return }
        batchImages.remove(at: index)
    }
    
    func clearBatch() {
        batchImages.removeAll()
        batchResults.removeAll()
        batchProgress = 0.0
    }
    
    func processBatch() {
        guard !batchImages.isEmpty else {
            errorMessage = "请先添加图片到批处理队列"
            return
        }
        
        isBatchProcessing = true
        batchResults.removeAll()
        batchProgress = 0.0
        errorMessage = nil
        
        let totalImages = batchImages.count
        var processedCount = 0
        
        // 使用异步队列处理批量图片
        let dispatchGroup = DispatchGroup()
        let processingQueue = DispatchQueue(label: "batch.processing.queue", attributes: .concurrent)
        
        for (index, image) in batchImages.enumerated() {
            dispatchGroup.enter()
            
            processingQueue.async {
                // 异步处理每张图片
                self.preprocessImageAsync(image) { processedImage in
                    defer {
                        processedCount += 1
                        DispatchQueue.main.async {
                            self.batchProgress = Double(processedCount) / Double(totalImages)
                            if processedCount == totalImages {
                                self.isBatchProcessing = false
                            }
                        }
                        dispatchGroup.leave()
                    }
                    
                    guard let processedImage = processedImage else {
                        return
                    }
                    
                    // 创建批处理项
                    let batchItem = BatchProcessingItem(
                        index: index,
                        imageData: processedImage.jpegData(compressionQuality: 0.8),
                        status: .processing
                    )
                    
                    DispatchQueue.main.async {
                        self.batchProcessingQueue.append(batchItem)
                        
                        // 调用相应的识别方法
                        switch self.recognitionMode {
                        case .product:
                            self.recognizeProductInBatch(processedImage, index: index)
                        case .text:
                            self.recognizeTextInBatch(processedImage, index: index)
                        case .barcode:
                            self.recognizeBarcodeInBatch(processedImage, index: index)
                        case .receipt:
                            self.recognizeReceiptInBatch(processedImage, index: index)
                        }
                    }
                }
            }
        }
        
        // 设置批处理完成回调
        dispatchGroup.notify(queue: .main) {
            self.isBatchProcessing = false
            print("Batch processing completed")
        }
    }
    
    // MARK: - Batch Recognition Methods
    private func recognizeProductInBatch(_ image: UIImage, index: Int) {
        // TODO: 实现批量商品识别API调用
        print("Batch product recognition for image \(index)")
        
        // 模拟异步处理
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.5...2.0)) { [weak self] in
            self?.updateBatchItemStatus(index: index, status: .completed)
        }
    }
    
    private func recognizeTextInBatch(_ image: UIImage, index: Int) {
        // TODO: 实现批量文字识别API调用
        print("Batch text recognition for image \(index)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.5...2.0)) { [weak self] in
            self?.updateBatchItemStatus(index: index, status: .completed)
        }
    }
    
    private func recognizeBarcodeInBatch(_ image: UIImage, index: Int) {
        // TODO: 实现批量条码识别API调用
        print("Batch barcode recognition for image \(index)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.5...2.0)) { [weak self] in
            self?.updateBatchItemStatus(index: index, status: .completed)
        }
    }
    
    private func recognizeReceiptInBatch(_ image: UIImage, index: Int) {
        // TODO: 实现批量小票识别API调用
        print("Batch receipt recognition for image \(index)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.5...2.0)) { [weak self] in
            self?.updateBatchItemStatus(index: index, status: .completed)
        }
    }
    
    private func updateBatchItemStatus(index: Int, status: BatchProcessingStatus) {
        if let itemIndex = batchProcessingQueue.firstIndex(where: { $0.index == index }) {
            batchProcessingQueue[itemIndex].status = status
        }
    }
    
    // MARK: - Item Creation
    private func createItemFromRecognition(_ result: AIRecognitionResult) {
        // 这里可以集成ItemViewModel来自动创建物品
        // 暂时只是保存识别结果
        print("Auto-creating item from recognition: \(result.name)")
    }
    
    func createItemFromResult(_ result: AIRecognitionResult) -> CreateItemRequest? {
        guard !result.name.isEmpty else { return nil }
        
        return CreateItemRequest(
            name: result.name,
            category: mapCategoryFromRecognition(result.category),
            brand: result.brand,
            quantity: 1.0,
            unit: result.unit,
            price: result.price,
            purchaseDate: Date(),
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: nil,
            location: result.location,
            subLocation: nil,
            notes: "通过AI识别创建",
            images: nil,
            barcode: nil, // TODO: 添加条码支持
            tags: [],
            consumptionRate: nil
        )
    }
    
    private func mapCategoryFromRecognition(_ category: String?) -> ItemCategory {
        guard let category = category?.lowercased() else { return .other }
        
        switch category {
        case "food", "食品", "食物":
            return .food
        case "daily", "日用品", "日常用品":
            return .daily
        case "skincare", "护肤品", "化妆品", "美容":
            return .skincare
        case "medicine", "药品", "医药":
            return .medicine
        case "cleaning", "清洁用品", "清洁":
            return .cleaning
        default:
            return .other
        }
    }
    
    // MARK: - History Management
    private func loadRecognitionHistory() {
        // 从本地存储加载识别历史
        processingQueue.async {
            if let data = UserDefaults.standard.data(forKey: "recognition_history"),
               let history = try? JSONDecoder().decode([AIRecognitionResult].self, from: data) {
                DispatchQueue.main.async {
                    self.recognitionHistory = history
                }
            }
        }
    }
    
    private func saveRecognitionHistory() {
        // 异步保存识别历史到本地存储
        processingQueue.async {
            let limitedHistory = Array(self.recognitionHistory.prefix(100)) // 只保存最近100条
            if let data = try? JSONEncoder().encode(limitedHistory) {
                UserDefaults.standard.set(data, forKey: "recognition_history")
            }
        }
    }
    
    // 批量保存识别历史，减少频繁的存储操作
    private func saveRecognitionHistoryWithDebounce() {
        processingQueue.asyncAfter(deadline: .now() + 1.0) {
            self.saveRecognitionHistory()
        }
    }
    
    func clearHistory() {
        recognitionHistory.removeAll()
        UserDefaults.standard.removeObject(forKey: "recognition_history")
    }
    
    func deleteHistoryItem(_ result: AIRecognitionResult) {
        recognitionHistory.removeAll { $0.id == result.id }
        saveRecognitionHistory()
    }
    
    // MARK: - Settings
    func updateConfidenceThreshold(_ threshold: Double) {
        confidenceThreshold = max(0.1, min(1.0, threshold))
        UserDefaults.standard.set(confidenceThreshold, forKey: "confidence_threshold")
    }
    
    func toggleAutoCreateItem() {
        autoCreateItem.toggle()
        UserDefaults.standard.set(autoCreateItem, forKey: "auto_create_item")
    }
    
    private func loadSettings() {
        confidenceThreshold = UserDefaults.standard.double(forKey: "confidence_threshold")
        if confidenceThreshold == 0 {
            confidenceThreshold = 0.7 // 默认值
        }
        
        autoCreateItem = UserDefaults.standard.bool(forKey: "auto_create_item")
    }
    
    // MARK: - Error Handling
    private func handleError(_ error: NetworkError) {
        switch error {
        case .unauthorized:
            errorMessage = "登录已过期，请重新登录"
        case .serverError(let code, let message):
            if code == 413 {
                errorMessage = "图片文件过大，请选择较小的图片"
            } else if code == 415 {
                errorMessage = "不支持的图片格式"
            } else {
                errorMessage = message ?? "服务器错误"
            }
        case .networkUnavailable:
            errorMessage = "网络连接失败，请检查网络设置"
        case .timeout:
            errorMessage = "请求超时，请重试"
        default:
            errorMessage = error.localizedDescription
        }
    }
    
    // API错误处理和重试机制
    private func handleAPIError(_ error: NetworkError, cacheKey: String) {
        // 检查是否需要重试
        if shouldRetry(for: cacheKey) {
            incrementRetryAttempt(for: cacheKey)
            
            // 延迟重试
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...3)) { [weak self] in
                self?.retryAPICall(cacheKey: cacheKey)
            }
            return
        }
        
        // 重试次数用尽，显示错误信息
        handleError(error)
        isLoading = false
        
        // 清理重试记录
        retryAttempts.removeValue(forKey: cacheKey)
    }
    
    // 重试API调用
    private func retryAPICall(cacheKey: String) {
        guard let image = selectedImage else { return }
        
        errorMessage = nil
        isLoading = true
        
        // 根据当前模式重试相应的API调用
        switch recognitionMode {
        case .product:
            recognizeProduct(image)
        case .text:
            recognizeText(image)
        case .barcode:
            recognizeBarcode(image)
        case .receipt:
            recognizeReceipt(image)
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - API Status Management
    private func resetAPIStatus() {
        apiCallStatus = .idle
        apiCallProgress = 0.0
        retryCount = 0
    }
    
    private func updateAPIStatus(_ status: APICallStatus) {
        DispatchQueue.main.async {
            self.apiCallStatus = status
            self.isLoading = status == .preparing || status == .uploading || status == .processing || status == .downloading
            
            switch status {
            case .uploading:
                self.apiCallProgress = 0.2
            case .processing:
                self.apiCallProgress = 0.5
            case .downloading:
                self.apiCallProgress = 0.8
            case .completed:
                self.apiCallProgress = 1.0
            case .failed:
                self.apiCallProgress = 0.0
                self.isLoading = false
            default:
                break
            }
        }
    }
    
    // 检查AI服务状态
    func checkAIServiceStatus() {
        apiService.getAIServiceStatus()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure = completion {
                        self?.apiServiceAvailable = false
                    }
                },
                receiveValue: { [weak self] response in
                    self?.apiServiceAvailable = response.data?.available ?? false
                }
            )
            .store(in: &cancellables)
    }
    
    // 获取API调用统计信息
    func getAPICallStats() -> (totalCalls: Int, successfulCalls: Int, failedCalls: Int, averageResponseTime: TimeInterval) {
        let total = recognitionHistory.count
        let successful = recognitionHistory.filter { $0.confidence >= confidenceThreshold }.count
        let failed = total - successful
        
        // 计算平均响应时间（这里使用模拟数据）
        let averageResponseTime: TimeInterval = 2.5
        
        return (total, successful, failed, averageResponseTime)
    }
    
    // MARK: - Utility Methods
    func formatConfidence(_ confidence: Double) -> String {
        return String(format: "%.1f%%", confidence * 100)
    }
    
    func getConfidenceColor(_ confidence: Double) -> Color {
        if confidence >= 0.8 {
            return .green
        } else if confidence >= 0.6 {
            return .orange
        } else {
            return .red
        }
    }
    
    func shareRecognitionResult(_ result: AIRecognitionResult) -> String {
        var shareText = "AI识别结果\n\n"
        
        shareText += "商品名称: \(result.name)\n"
        shareText += "品牌: \(result.brand)\n"
        shareText += "分类: \(result.category)\n"
        
        if let price = result.price {
            shareText += "价格: ¥\(String(format: "%.2f", price))\n"
        }
        
        shareText += "置信度: \(formatConfidence(result.confidence))\n"
        shareText += "识别时间: \(DateFormatter.localizedString(from: result.recognizedAt ?? Date(), dateStyle: .medium, timeStyle: .short))"
        
        return shareText
    }
}