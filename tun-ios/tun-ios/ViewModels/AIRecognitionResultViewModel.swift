//
//  AIRecognitionResultViewModel.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AIRecognitionResultViewModel: ObservableObject {
    @Published var recognitionResult: AIRecognitionResult?
    @Published var capturedImage: UIImage?
    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var showingError = false
    @Published var isEditing = false
    @Published var editedItem = EditedItem()
    @Published var savedItem: Item?
    @Published var showingSuccess = false
    @Published var showingShareSheet = false

    private let apiService: APIService
    private var cancellables = Set<AnyCancellable>()

    // 动画状态
    @Published var confidenceProgress: Double = 0
    @Published var cardAppearOffset: CGFloat = 50
    @Published var contentOpacity: Double = 0

    init(apiService: APIService = APIService.shared) {
        self.apiService = apiService
    }

    // MARK: - 公共方法
    func performRecognition(image: UIImage) {
        guard !isLoading else { return }

        capturedImage = image
        isLoading = true
        errorMessage = ""

        Task {
            do {
                let result = try await recognizeItemFromImage(image)
                await MainActor.run {
                    self.recognitionResult = result
                    self.isLoading = false
                    self.populateEditedItem(from: result)
                    self.startAnimations()
                }
            } catch {
                await MainActor.run {
                    self.handleError(error)
                }
            }
        }
    }

    func saveItem() {
        guard let result = recognitionResult else {
            showError("没有识别结果")
            return
        }

        isLoading = true

        Task {
            do {
                let item = try await createItemFromRecognition(result)
                await MainActor.run {
                    self.savedItem = item
                    self.isLoading = false
                    self.showingSuccess = true
                }
            } catch {
                await MainActor.run {
                    self.handleError(error)
                }
            }
        }
    }

    func updateEditedItem(from result: AIRecognitionResult) {
        editedItem = EditedItem(
            name: result.name,
            brand: result.brand,
            category: result.category,
            quantity: "\(result.quantity)",
            expiryDate: result.expiryDate ?? ""
        )
    }

    func resetToOriginalResult() {
        guard let result = recognitionResult else { return }
        populateEditedItem(from: result)
    }

    // MARK: - 私有方法
    private func recognizeItemFromImage(_ image: UIImage) async throws -> AIRecognitionResult {
        // 模拟网络请求延迟
        try await Task.sleep(nanoseconds: 2_000_000_000)

        // 这里应该调用实际的AI识别API
        // 现在返回模拟结果
        return AIRecognitionResult(
            name: "苹果 iPhone 15 Pro",
            category: "电子产品",
            brand: "Apple",
            suggestedPrice: 7999.0,
            quantity: 1.0,
            unit: "台",
            location: "默认位置",
            confidence: 0.95,
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: nil,
            consumptionRate: nil,
            aiRecognition: AIRecognitionInfo(
                confidence: 0.95,
                originalData: AIRecognitionOriginalData(
                    name: "苹果 iPhone 15 Pro",
                    category: "电子产品",
                    brand: "Apple",
                    price: 7999.0,
                    quantity: 1.0,
                    unit: "台",
                    location: "默认位置",
                    confidence: 0.95,
                    productionDate: nil,
                    shelfLife: nil,
                    shelfLifeUnit: nil,
                    expiryDate: nil,
                    consumptionRate: nil
                ),
                recommendedLocation: "默认位置",
                aiSuggestedLocation: "默认位置",
                isVerified: false
            )
        )
    }

    private func createItemFromRecognition(_ result: AIRecognitionResult) async throws -> Item {
        // 首先需要获取当前用户ID
        guard let userId = getCurrentUserId() else {
            throw APIError.invalidRequest
        }

        // 构建创建物品的请求
        let createRequest = CreateItemRequest(
            name: editedItem.name.isEmpty ? result.name : editedItem.name,
            category: parseCategory(from: editedItem.category.isEmpty ? result.category : editedItem.category),
            brand: editedItem.brand.isEmpty ? result.brand : editedItem.brand,
            quantity: parseQuantity(from: editedItem.quantity.isEmpty ? "\(result.quantity)" : editedItem.quantity),
            unit: parseUnit(from: editedItem.quantity.isEmpty ? result.unit : editedItem.quantity),
            price: result.suggestedPrice, // 使用suggestedPrice而不是price
            purchaseDate: nil, // API没有返回purchaseDate
            productionDate: result.productionDate,
            shelfLife: result.shelfLife,
            shelfLifeUnit: result.shelfLifeUnit,
            expiryDate: result.expiryDate != nil ? parseDateFromString(result.expiryDate!) : nil,
            location: editedItem.location.isEmpty ? result.location : editedItem.location,
            subLocation: editedItem.subLocation.isEmpty ? nil : editedItem.subLocation,
            notes: editedItem.notes.isEmpty ? nil : editedItem.notes,
            images: capturedImage != nil ? [saveImageToTempDirectory(capturedImage!)] : nil,
            barcode: nil,
            tags: nil,
            consumptionRate: result.consumptionRate
        )

        // 调用API创建物品
        return try await withCheckedThrowingContinuation { continuation in
            apiService.createItem(createRequest)
                .sink(
                    receiveCompletion: { completion in
                        switch completion {
                        case .finished:
                            break
                        case .failure(let error):
                            continuation.resume(throwing: error)
                        }
                    },
                    receiveValue: { response in
                        continuation.resume(returning: response.data)
                    }
                )
                .store(in: &cancellables)
        }
    }

    private func getCurrentUserId() -> Int? {
        // 从TokenManager或UserDefaults获取当前用户ID
        // 这里应该实现真实的用户ID获取逻辑
        return 1 // 暂时返回固定值用于测试
    }

    func populateEditedItem(from result: AIRecognitionResult) {
        editedItem = EditedItem(
            name: result.name,
            brand: result.brand,
            category: result.category,
            quantity: "\(result.quantity)",
            expiryDate: result.expiryDate ?? ""
        )
    }

    private func parseCategory(from string: String) -> ItemCategory {
        let lowercaseString = string.lowercased()

        switch lowercaseString {
        case let str where str.contains("食品") || str.contains("食物") || str.contains("吃"):
            return .food
        case let str where str.contains("护肤") || str.contains("美容") || str.contains("化妆"):
            return .skincare
        case let str where str.contains("药") || str.contains("医疗"):
            return .medicine
        case let str where str.contains("清洁") || str.contains("洗"):
            return .cleaning
        case let str where str.contains("日常") || str.contains("用品"):
            return .daily
        default:
            return .other
        }
    }

    private func parseQuantity(from string: String) -> Double {
        let pattern = #"(\d+(?:\.\d+)?)\s*([a-zA-Z\u4e00-\u9fa5]*)"#
        let regex = try? NSRegularExpression(pattern: pattern)
        let range = NSRange(location: 0, length: string.utf16.count)

        if let match = regex?.firstMatch(in: string, options: [], range: range),
           let numberRange = Range(match.range(at: 1), in: string),
           let number = Double(string[numberRange]) {
            return number
        }

        return 1.0
    }

    private func parseUnit(from string: String) -> String {
        let pattern = #"\d+(?:\.\d+)?\s*([a-zA-Z\u4e00-\u9fa5]*)"#
        let regex = try? NSRegularExpression(pattern: pattern)
        let range = NSRange(location: 0, length: string.utf16.count)

        if let match = regex?.firstMatch(in: string, options: [], range: range),
           let unitRange = Range(match.range(at: 1), in: string) {
            let unit = String(string[unitRange])
            return unit.isEmpty ? "个" : unit
        }

        return "个"
    }

    private func saveImageToTempDirectory(_ image: UIImage) -> String {
        // 这里应该实现图片保存逻辑
        // 将图片保存到临时目录或上传到服务器
        // 返回图片路径或URL
        return "temp_image_\(Date().timeIntervalSince1970).jpg"
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }

    private func parseDateFromString(_ dateString: String) -> Date? {
        let formatters: [DateFormatter] = [
            createFormatter(format: "yyyy-MM-dd"),
            createFormatter(format: "yyyy-MM-dd'T'HH:mm:ss.SSSZ"),
            createFormatter(format: "yyyy-MM-dd HH:mm:ss"),
            createFormatter(format: "yyyy/MM/dd"),
            createFormatter(format: "MM/dd/yyyy")
        ]

        for formatter in formatters {
            if let date = formatter.date(from: dateString) {
                return date
            }
        }
        return nil
    }

    private func createFormatter(format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.timeZone = TimeZone.current
        return formatter
    }

    private func handleError(_ error: Error) {
        isLoading = false
        if let apiError = error as? APIError {
            errorMessage = apiError.errorDescription ?? "识别失败"
        } else {
            errorMessage = error.localizedDescription
        }
        showingError = true
    }

    private func showError(_ message: String) {
        errorMessage = message
        showingError = true
    }

    // MARK: - 动画控制
    func startAnimations() {
        withAnimation(.easeOut(duration: 0.8)) {
            cardAppearOffset = 0
            contentOpacity = 1
        }

        withAnimation(.easeOut(duration: 1.5).delay(0.5)) {
            confidenceProgress = recognitionResult?.confidence ?? 0
        }
    }
}

// MARK: - 编辑物品模型
struct EditedItem {
    var name: String = ""
    var brand: String = ""
    var category: String = ""
    var quantity: String = ""
    var expiryDate: String = ""
    var location: String = ""
    var subLocation: String = ""
    var notes: String = ""

    init() {}

    init(
        name: String,
        brand: String,
        category: String,
        quantity: String,
        expiryDate: String,
        location: String = "",
        subLocation: String = "",
        notes: String = ""
    ) {
        self.name = name
        self.brand = brand
        self.category = category
        self.quantity = quantity
        self.expiryDate = expiryDate
        self.location = location
        self.subLocation = subLocation
        self.notes = notes
    }
}

