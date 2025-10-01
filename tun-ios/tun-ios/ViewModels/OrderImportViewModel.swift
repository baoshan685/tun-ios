//
//  OrderImportViewModel.swift
//  Order Import Technical Verification
//
//  Created by Assistant on 2025-09-18.
//

import Foundation
import Combine
import SwiftUI
import WebKit

// MARK: - Import Error Types
enum ImportError: Error, LocalizedError {
    case networkError(String)
    case platformNotSupported(PlatformType)
    case authenticationRequired
    case dataParsingError(String)
    case validationError(String)
    case quotaExceeded
    case serverError(Int)
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "网络错误: \(message)"
        case .platformNotSupported(let platform):
            return "不支持的平台: \(platform.displayName)"
        case .authenticationRequired:
            return "需要登录账户"
        case .dataParsingError(let message):
            return "数据解析错误: \(message)"
        case .validationError(let message):
            return "数据验证错误: \(message)"
        case .quotaExceeded:
            return "已达到导入限制"
        case .serverError(let code):
            return "服务器错误 (\(code))"
        case .unknownError(let message):
            return "未知错误: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "请检查网络连接后重试"
        case .platformNotSupported:
            return "请选择支持的电商平台"
        case .authenticationRequired:
            return "请先登录您的账户"
        case .dataParsingError:
            return "请刷新页面后重试"
        case .validationError:
            return "请检查订单数据格式"
        case .quotaExceeded:
            return "请稍后再试或联系客服"
        case .serverError:
            return "服务暂时不可用，请稍后重试"
        case .unknownError:
            return "请重启应用后重试"
        }
    }
    
    var isRetryable: Bool {
        switch self {
        case .networkError, .serverError, .dataParsingError:
            return true
        default:
            return false
        }
    }
}

// MARK: - Import Statistics
struct ImportStatistics {
    var totalAttempted: Int = 0
    var totalSucceeded: Int = 0
    var totalFailed: Int = 0
    var totalSkipped: Int = 0
    var totalAmount: Double = 0.0
    var platformCounts: [PlatformType: Int] = [:]
    var errorCounts: [String: Int] = [:]
    var startTime: Date?
    var endTime: Date?
    
    var successRate: Double {
        guard totalAttempted > 0 else { return 0.0 }
        return Double(totalSucceeded) / Double(totalAttempted)
    }
    
    var duration: TimeInterval {
        guard let start = startTime, let end = endTime else { return 0 }
        return end.timeIntervalSince(start)
    }
    
    mutating func reset() {
        totalAttempted = 0
        totalSucceeded = 0
        totalFailed = 0
        totalSkipped = 0
        totalAmount = 0.0
        platformCounts.removeAll()
        errorCounts.removeAll()
        startTime = nil
        endTime = nil
    }
    
    mutating func recordSuccess(order: Order) {
        totalSucceeded += 1
        totalAmount += order.totalAmount
        platformCounts[order.platform, default: 0] += 1
    }
    
    mutating func recordFailure(error: String) {
        totalFailed += 1
        errorCounts[error, default: 0] += 1
    }
    
    mutating func recordSkipped() {
        totalSkipped += 1
    }
}

// MARK: - Order Import View Model
class OrderImportViewModel: ObservableObject, WebServiceDelegate {
    
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var warningMessage: String?
    @Published var detectedPlatform: PlatformType = .unknown
    @Published var currentURL: URL?
    @Published var extractedOrders: [Order] = []
    @Published var importProgress: Double = 0.0
    @Published var isImporting = false
    @Published var lastError: ImportError?
    @Published var retryCount: Int = 0
    @Published var importStatistics: ImportStatistics = ImportStatistics()
    
    // WebView状态
    @Published var canGoBack = false
    @Published var canGoForward = false
    @Published var pageTitle = ""
    
    // 导入设置
    @Published var autoDetectPlatform = true
    @Published var skipExistingOrders = true
    @Published var importWithImages = true
    @Published var maxRetryAttempts = 3
    @Published var enableDetailedLogging = false
    
    // MARK: - Private Properties
    private lazy var webService: WebService = {
            return WebService(delegate: self)
    }()
    private let platformDetector = PlatformDetector()
    private var cancellables = Set<AnyCancellable>()
    private let importQueue = DispatchQueue(label: "order.import.queue", qos: .userInitiated)
    
    // MARK: - Initialization
    init() {
        setupBindings()
    }
    
    // MARK: - Setup
    private func setupBindings() {
        webService.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.isLoading = isLoading
            }
            .store(in: &cancellables)
        
        webService.$currentURL
            .receive(on: DispatchQueue.main)
            .sink { [weak self] url in
                self?.currentURL = url
            }
            .store(in: &cancellables)
        
        webService.$detectedPlatform
            .receive(on: DispatchQueue.main)
            .sink { [weak self] platform in
                self?.detectedPlatform = platform
            }
            .store(in: &cancellables)
        
        webService.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] errorMessage in
                self?.errorMessage = errorMessage
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    func getWebView() -> WKWebView? {
        return webService.getWebView()
    }
    
    func loadURL(_ urlString: String) {
        guard let url = URL(string: urlString) else {
            handleError(ImportError.validationError("无效的URL格式"), context: "loadURL")
            return
        }
        
        clearMessages()
        resetRetryCount()
        webService.loadURL(url)
    }
    
    func loadPlatformLoginPage(_ platform: PlatformType) {
        guard let loginURL = platformDetector.getLoginURL(for: platform) else {
            handleError(ImportError.platformNotSupported(platform), context: "loadPlatformLoginPage")
            return
        }
        
        clearMessages()
        resetRetryCount()
        webService.loadURL(loginURL)
    }
    
    func loadPlatformOrderPage(_ platform: PlatformType) {
        guard let orderURL = platformDetector.getOrderPageURL(for: platform) else {
            handleError(ImportError.platformNotSupported(platform), context: "loadPlatformOrderPage")
            return
        }
        
        clearMessages()
        resetRetryCount()
        webService.loadURL(orderURL)
    }
    
    func detectPlatform() {
        guard let url = currentURL else {
            handleError(ImportError.validationError("没有当前页面"), context: "detectPlatform")
            return
        }
        
        clearMessages()
        isLoading = true
        
        importQueue.async { [weak self] in
            // 从WebView获取HTML内容
            self?.getHTMLContent { [weak self] htmlContent in
                let result = self?.platformDetector.detectPlatform(from: url, htmlContent: htmlContent)
                
                DispatchQueue.main.async {
                    self?.isLoading = false
                    
                    if let result = result {
                        self?.detectedPlatform = result.platform
                        self?.webService.setDetectedPlatform(result.platform)
                        self?.updateNavigationState()
                        self?.resetRetryCount()
                        
                        if result.confidence > 0.5 {
                            self?.successMessage = "检测到平台: \(result.platform.displayName) (置信度: \(Int(result.confidence * 100))%)"
                        } else {
                            self?.handleError(ImportError.dataParsingError("平台识别置信度过低: \(Int(result.confidence * 100))%"), context: "detectPlatform")
                        }
                    } else {
                        self?.handleError(ImportError.dataParsingError("无法解析页面内容"), context: "detectPlatform")
                    }
                }
            }
        }
    }
    
    func extractOrders() {
        guard detectedPlatform != .unknown else {
            handleError(ImportError.platformNotSupported(.unknown), context: "extractOrders")
            return
        }
        
        clearMessages()
        isImporting = true
        importProgress = 0.0
        importStatistics.startTime = Date()
        
        if enableDetailedLogging {
            print("[OrderImport] 开始提取订单，平台: \(detectedPlatform.displayName)")
        }
        
        // 模拟进度更新
        Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                if self.importProgress < 0.8 {
                    self.importProgress += 0.1
                }
            }
            .store(in: &cancellables)
        
        webService.extractOrderData()
    }
    
    func startBatchImport() {
        guard !extractedOrders.isEmpty else {
            handleError(ImportError.validationError("没有可导入的订单"), context: "startBatchImport")
            return
        }
        
        clearMessages()
        isImporting = true
        importProgress = 0.0
        importStatistics.reset()
        importStatistics.startTime = Date()
        importStatistics.totalAttempted = extractedOrders.count
        
        if enableDetailedLogging {
            print("[OrderImport] 开始批量导入 \(extractedOrders.count) 个订单")
        }
        
        importQueue.async { [weak self] in
            guard let self = self else { return }
            
            let totalOrders = self.extractedOrders.count
            var processedCount = 0
            
            for (index, order) in self.extractedOrders.enumerated() {
                do {
                    // 检查是否跳过已存在的订单
                    if self.skipExistingOrders && self.orderExists(order) {
                        self.importStatistics.recordSkipped()
                        processedCount += 1
                        
                        DispatchQueue.main.async {
                            self.importProgress = Double(processedCount) / Double(totalOrders)
                        }
                        
                        if self.enableDetailedLogging {
                            print("[OrderImport] 跳过已存在订单: \(order.orderNumber)")
                        }
                        continue
                    }
                    
                    // 导入订单
                    try self.importOrderWithValidation(order)
                    self.importStatistics.recordSuccess(order: order)
                    processedCount += 1
                    
                    DispatchQueue.main.async {
                        self.importProgress = Double(processedCount) / Double(totalOrders)
                    }
                    
                    if self.enableDetailedLogging {
                        print("[OrderImport] 成功导入订单 \(index + 1)/\(totalOrders): \(order.orderNumber)")
                    }
                    
                } catch {
                    self.importStatistics.recordFailure(error: error.localizedDescription)
                    processedCount += 1
                    
                    DispatchQueue.main.async {
                        self.importProgress = Double(processedCount) / Double(totalOrders)
                        if self.enableDetailedLogging {
                            self.warningMessage = "订单 \(order.orderNumber) 导入失败: \(error.localizedDescription)"
                        }
                    }
                    
                    if self.enableDetailedLogging {
                        print("[OrderImport] 导入失败 \(index + 1)/\(totalOrders): \(order.orderNumber) - \(error)")
                    }
                }
                
                // 添加小延迟避免过于频繁的操作
                Thread.sleep(forTimeInterval: 0.1)
            }
            
            DispatchQueue.main.async {
                self.isImporting = false
                self.importProgress = 1.0
                self.importStatistics.endTime = Date()
                
                let stats = self.importStatistics
                let successMessage = "导入完成: 成功 \(stats.totalSucceeded)，失败 \(stats.totalFailed)，跳过 \(stats.totalSkipped)"
                self.successMessage = successMessage
                
                if self.enableDetailedLogging {
                    print("[OrderImport] \(successMessage)")
                    print("[OrderImport] 总金额: ¥\(String(format: "%.2f", stats.totalAmount))")
                    print("[OrderImport] 耗时: \(String(format: "%.1f", stats.duration))秒")
                    print("[OrderImport] 成功率: \(String(format: "%.1f", stats.successRate * 100))%")
                }
                
                // 只清空成功导入的订单
                if stats.totalFailed == 0 {
                    self.extractedOrders.removeAll()
                } else {
                    // 保留失败的订单供重试
                    self.warningMessage = "部分订单导入失败，可点击重试"
                }
                
                self.resetRetryCount()
            }
        }
    }
    
    func clearExtractedOrders() {
        extractedOrders.removeAll()
        clearMessages()
    }
    
    func updateNavigationState() {
        guard let webView = webService.getWebView() else { return }
        
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        pageTitle = webView.title ?? ""
    }
    
    func goBack() {
        webService.getWebView()?.goBack()
        updateNavigationState()
    }
    
    func goForward() {
        webService.getWebView()?.goForward()
        updateNavigationState()
    }
    
    func reload() {
        webService.getWebView()?.reload()
        updateNavigationState()
    }
    
    func stopLoading() {
        webService.getWebView()?.stopLoading()
        updateNavigationState()
    }
    
    // MARK: - Private Methods
    private func getHTMLContent(completion: @escaping (String?) -> Void) {
        guard let webView = webService.getWebView() else {
            completion(nil)
            return
        }
        
        let script = "document.documentElement.outerHTML"
        webView.evaluateJavaScript(script) { result, error in
            if let html = result as? String {
                completion(html)
            } else {
                completion(nil)
            }
        }
    }
    
    private func importOrder(_ order: Order) {
        // 这里实现实际的订单导入逻辑
        // 例如保存到Core Data或发送到服务器
        
        print("导入订单: \(order.orderNumber)")
        print("平台: \(order.platform.displayName)")
        print("商品数量: \(order.items.count)")
        print("总金额: ¥\(order.totalAmount)")
        
        // 模拟导入操作
        Thread.sleep(forTimeInterval: 0.05)
    }
    
    private func importOrderWithValidation(_ order: Order) throws {
        // 验证订单数据
        guard !order.orderNumber.isEmpty else {
            throw ImportError.validationError("订单号不能为空")
        }
        
        guard order.totalAmount >= 0 else {
            throw ImportError.validationError("订单金额不能为负数")
        }
        
        guard !order.items.isEmpty else {
            throw ImportError.validationError("订单必须包含至少一个商品")
        }
        
        // 验证商品数据
        for item in order.items {
            guard !item.name.isEmpty else {
                throw ImportError.validationError("商品名称不能为空")
            }
            
            guard item.price >= 0 else {
                throw ImportError.validationError("商品价格不能为负数")
            }
            
            guard item.quantity > 0 else {
                throw ImportError.validationError("商品数量必须大于0")
            }
        }
        
        // 模拟网络错误（用于测试）
        if order.orderNumber.contains("ERROR") {
            throw ImportError.networkError("模拟网络连接失败")
        }
        
        // 执行实际导入
        importOrder(order)
    }
    
    private func orderExists(_ order: Order) -> Bool {
        // 检查订单是否已存在
        // 这里可以根据实际需求实现，比如检查本地数据库
        
        return false
    }
    
    private func clearMessages() {
        errorMessage = nil
        successMessage = nil
        warningMessage = nil
        lastError = nil
    }
    
    private func handleError(_ error: Error, context: String = "") {
        let importError: ImportError
        
        if let webServiceError = error as? WebServiceError {
            importError = mapWebServiceError(webServiceError)
        } else if let customError = error as? ImportError {
            importError = customError
        } else {
            importError = .unknownError(error.localizedDescription)
        }
        
        lastError = importError
        errorMessage = importError.errorDescription
        
        if enableDetailedLogging {
            print("[OrderImport] Error in \(context): \(importError)")
        }
        
        // 记录错误统计
        importStatistics.recordFailure(error: importError.errorDescription ?? "Unknown error")
        
        // 显示恢复建议
        if let suggestion = importError.recoverySuggestion {
            warningMessage = suggestion
        }
    }
    
    private func mapWebServiceError(_ error: WebServiceError) -> ImportError {
        switch error {
        case .networkError(let underlyingError):
            return .networkError("网络连接失败: \(underlyingError.localizedDescription)")
        case .webViewNotInitialized:
            return .validationError("WebView未初始化")
        case .pageNotLoaded:
            return .validationError("页面未加载完成")
        case .platformNotSupported:
            return .platformNotSupported(.unknown)
        case .extractionFailed(let message):
            return .dataParsingError("订单提取失败: \(message)")
        case .timeout:
            return .networkError("请求超时")
        case .unknown(let underlyingError):
            return .unknownError("未知错误: \(underlyingError.localizedDescription)")
        }
    }
    
    private func canRetry() -> Bool {
        guard let error = lastError else { return false }
        return error.isRetryable && retryCount < maxRetryAttempts
    }
    
    func retryLastOperation() {
        guard canRetry() else {
            warningMessage = "已达到最大重试次数"
            return
        }
        
        retryCount += 1
        clearMessages()
        
        // 根据上次的操作类型重试
        if isImporting {
            extractOrders()
        } else if !extractedOrders.isEmpty {
            startBatchImport()
        }
    }
    
    private func resetRetryCount() {
        retryCount = 0
    }
    
    // MARK: - Web Service Delegate
    func webService(_ service: WebService, didDetectPlatform platform: PlatformType) {
        DispatchQueue.main.async {
            self.detectedPlatform = platform
            self.resetRetryCount()
            self.successMessage = "检测到平台: \(platform.displayName)"
            
            if self.enableDetailedLogging {
                print("[OrderImport] WebService检测到平台: \(platform.displayName)")
            }
        }
    }
    
    func webService(_ service: WebService, didUpdateProgress progress: Double) {
        DispatchQueue.main.async {
            self.importProgress = progress
            
            if self.enableDetailedLogging {
                print("[OrderImport] 进度更新: \(Int(progress * 100))%")
            }
        }
    }
    
    func webService(_ service: WebService, didExtractOrder order: Order) {
        DispatchQueue.main.async {
            // 检查是否已存在相同订单
            if !self.extractedOrders.contains(where: { $0.orderNumber == order.orderNumber }) {
                self.extractedOrders.append(order)
                self.successMessage = "成功提取订单: \(order.orderNumber) (总计: \(self.extractedOrders.count))"
                
                if self.enableDetailedLogging {
                    print("[OrderImport] 提取到新订单: \(order.orderNumber), 平台: \(order.platform.displayName), 金额: ¥\(order.totalAmount)")
                }
            } else {
                self.warningMessage = "订单 \(order.orderNumber) 已存在，跳过"
                
                if self.enableDetailedLogging {
                    print("[OrderImport] 跳过重复订单: \(order.orderNumber)")
                }
            }
        }
    }
    
    func webService(_ service: WebService, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.handleError(error, context: "WebService")
            self.isImporting = false
            self.importStatistics.endTime = Date()
            
            if self.enableDetailedLogging {
                print("[OrderImport] WebService错误: \(error)")
            }
        }
    }
    
    // MARK: - Utility Methods
    func getPlatformIcon(for platform: PlatformType) -> String {
        switch platform {
        case .taobao: return "🛒"
        case .tmall: return "🛍️"
        case .jd: return "📦"
        case .pdd: return "🎯"
        case .suning: return "🏪"
        case .kaola: return "🌍"
        case .unknown: return "❓"
        }
    }
    
    func getPlatformColor(for platform: PlatformType) -> Color {
        switch platform {
        case .taobao: return .orange
        case .tmall: return .red
        case .jd: return .blue
        case .pdd: return .green
        case .suning: return .yellow
        case .kaola: return .purple
        case .unknown: return .gray
        }
    }
    
    func formatAmount(_ amount: Double) -> String {
        return String(format: "¥%.2f", amount)
    }
    
    func formatOrderStatus(_ status: OrderStatus) -> String {
        return status.displayName
    }
    
    func getOrderStatusColor(_ status: OrderStatus) -> Color {
        switch status {
        case .pending: return .orange
        case .paid: return .blue
        case .shipped: return .purple
        case .delivered: return .green
        case .completed: return .green
        case .cancelled: return .red
        case .refunded: return .gray
        case .unknown: return .gray
        }
    }
    
    // MARK: - Validation
    func canExtractOrders() -> Bool {
        return detectedPlatform != .unknown && !isLoading
    }
    
    func canImportOrders() -> Bool {
        return !extractedOrders.isEmpty && !isImporting
    }
    
    // MARK: - Statistics
    func getImportStatistics() -> (totalOrders: Int, totalAmount: Double, platforms: [PlatformType]) {
        let totalOrders = extractedOrders.count
        let totalAmount = extractedOrders.reduce(0) { $0 + $1.totalAmount }
        let platforms = Array(Set(extractedOrders.map { $0.platform }))
        
        return (totalOrders, totalAmount, platforms)
    }
}