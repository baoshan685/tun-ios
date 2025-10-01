//
//  APIService.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Combine
import UIKit

// AI相关类型定义从 AIRecognition.swift 导入

// 以下类型定义在 APIService 中使用
struct AIRecognitionResponse: Codable {
    let success: Bool
    let data: AIRecognitionData?
    let message: String?
    let error: String?
}

struct AIRecognitionData: Codable {
    let items: [AIItem]
    let processingTime: Double
}

struct AIItem: Codable {
    let name: String
    let category: String
    let brand: String?
    let price: Double?
    let quantity: Int
    let unit: String
    let location: String?
    let confidence: Double
    let expiryDays: Int?
    let purchaseDate: String?
    let expiryDate: String?
    let consumptionRate: AIConsumptionRate?
}

struct AIConsumptionRate: Codable {
    let quantity: Int
    let period: Int
    let unit: String
}

// MARK: - 向后兼容性扩展
extension AIItem {
    func toAIRecognitionResult() -> AIRecognitionResult {
        return AIRecognitionResult(
            name: self.name,
            category: self.category,
            brand: self.brand ?? "",
            suggestedPrice: self.price,
            quantity: Double(self.quantity),
            unit: self.unit,
            location: self.location ?? "默认位置",
            confidence: self.confidence,
            productionDate: nil,
            shelfLife: self.expiryDays,
            shelfLifeUnit: self.expiryDays != nil ? "天" : nil,
            expiryDate: self.expiryDate,
            consumptionRate: self.consumptionRate?.toConsumptionRate(),
            aiRecognition: nil
        )
    }
}

extension AIConsumptionRate {
    func toConsumptionRate() -> ConsumptionRate {
        return ConsumptionRate(
            quantity: Double(self.quantity),
            unit: self.unit,
            period: String(self.period)
        )
    }
}

// 为了兼容性保留的旧数据结构
struct AIRecognitionResponseData: Codable {
    let items: [AIRecognitionResult]
    let metadata: AIRecognitionMetadata
}

struct AIRecognitionMetadata: Codable {
    let imageSize: Int
    let processingTime: Int
    let aiProvider: String

    enum CodingKeys: String, CodingKey {
        case imageSize
        case processingTime
        case aiProvider
    }
}

struct APIUsageInfo: Codable {
    let tokensUsed: Int?
    let cost: Double?
    
    enum CodingKeys: String, CodingKey {
        case tokensUsed = "tokens_used"
        case cost
    }
}

struct AIServiceStatusResponse: Codable {
    let success: Bool
    let data: AIServiceStatus?
    let message: String?
}

struct AIServiceStatus: Codable {
    let available: Bool
    let provider: String
    let responseTime: Double?
    let lastCheck: Date
    
    enum CodingKeys: String, CodingKey {
        case available, provider
        case responseTime = "response_time"
        case lastCheck = "last_check"
    }
}

struct ConsumptionRate: Codable, Equatable {
    let quantity: Double
    let unit: String
    let period: String
    
    // Custom decoding to handle period that might come as number or string
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        quantity = try container.decode(Double.self, forKey: .quantity)
        unit = try container.decode(String.self, forKey: .unit)

        // Handle period that might come as number or string
        if let periodInt = try? container.decode(Int.self, forKey: .period) {
            period = String(periodInt)
        } else if let periodDouble = try? container.decode(Double.self, forKey: .period) {
            period = String(Int(periodDouble))
        } else {
            period = try container.decode(String.self, forKey: .period)
        }
    }

    // Standard initializer
    init(quantity: Double, unit: String, period: String) {
        self.quantity = quantity
        self.unit = unit
        self.period = period
    }
}

struct AIRecognitionResult: Codable {
    let name: String
    let category: String
    let brand: String
    let suggestedPrice: Double?
    let quantity: Double
    let unit: String
    let location: String
    let confidence: Double
    let productionDate: Date?
    let shelfLife: Int?
    let shelfLifeUnit: String?
    let expiryDate: String?
    let consumptionRate: ConsumptionRate?
    let aiRecognition: AIRecognitionInfo?

    // 计算属性，为了向后兼容
    var price: Double? {
        return suggestedPrice
    }

    // 为了向后兼容，提供默认值
    var id: String? { return nil }
    var recognitionType: String? { return "product" }
    var expiryDays: Int? { return nil }
    var recognizedAt: Date? { return Date() }
    var imageUrl: String? { return nil }
    var extractedInfo: [String: String]? { return nil }
    var purchaseDate: String? { return nil }

    enum CodingKeys: String, CodingKey {
        case name, category, brand, quantity, unit, location, confidence
        case suggestedPrice
        case productionDate
        case shelfLife
        case shelfLifeUnit
        case expiryDate
        case consumptionRate
        case aiRecognition
    }
}

struct AIRecognitionInfo: Codable {
    let confidence: Double
    let originalData: AIRecognitionOriginalData
    let recommendedLocation: String
    let aiSuggestedLocation: String
    let isVerified: Bool
}

struct AIRecognitionOriginalData: Codable {
    let name: String
    let category: String
    let brand: String
    let price: Double?
    let quantity: Double
    let unit: String
    let location: String
    let confidence: Double
    let productionDate: Date?
    let shelfLife: Int?
    let shelfLifeUnit: String?
    let expiryDate: String?
    let consumptionRate: ConsumptionRate?
}

struct AIRecognitionRequest: Codable {
    let image: Data
    let options: AIRecognitionOptions?
}

struct AIRecognitionOptions: Codable {
    let includePrice: Bool
    let includeExpiry: Bool
    let includeConsumption: Bool
    
    enum CodingKeys: String, CodingKey {
        case includePrice = "include_price"
        case includeExpiry = "include_expiry"
        case includeConsumption = "include_consumption"
    }
}



struct UserResponse: Codable {
    let data: User
    let message: String?
}

struct MessageResponse: Codable {
    let message: String
    let success: Bool
}

struct FeedbackData: Codable {
    let type: String
    let content: String
    let rating: Int?
    let metadata: [String: String]
    let timestamp: String
}

struct EmptyResponse: Codable {
    let success: Bool
    let message: String?
}

// MARK: - API Service
class APIService {
    static let shared = APIService()
    private let networkService = NetworkService.shared
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    // MARK: - Auth API
    func login(_ request: LoginRequest) -> AnyPublisher<AuthResponse, NetworkError> {
        print("🌐 [APIService] 开始登录API调用")
        print("📧 [APIService] 邮箱: \(request.email)")
        print("🔒 [APIService] 密码长度: \(request.password.count)")
        
        print("📝 [APIService] 创建登录请求: \(request)")
        
        return networkService.request(APIRequest.login(request), responseType: AuthResponse.self)
            .handleEvents(
                receiveSubscription: { _ in
                    print("🔄 [APIService] 网络请求已开始")
                },
                receiveOutput: { response in
                    print("✅ [APIService] 收到登录响应")
                    if let userData = response.data {
                        print("👤 [APIService] 用户: \(userData.user.username)")
                        print("🔑 [APIService] Token长度: \(userData.token.count)")
                    } else {
                        print("⚠️ [APIService] 响应中没有用户数据")
                    }
                },
                receiveCompletion: { completion in
                    switch completion {
                    case .finished:
                        print("✅ [APIService] 登录请求成功完成")
                    case .failure(let error):
                        print("❌ [APIService] 登录请求失败: \(error)")
                    }
                },
                receiveCancel: {
                    print("🚫 [APIService] 登录请求被取消")
                }
            )
            .eraseToAnyPublisher()
    }
    
    func register(_ request: RegisterRequest) -> AnyPublisher<AuthResponse, NetworkError> {
        return networkService.request(APIRequest.register(request), responseType: AuthResponse.self)
    }
    
    func logout() -> AnyPublisher<MessageResponse, NetworkError> {
        return networkService.request(APIRequest.logout, responseType: MessageResponse.self)
    }
    
    func refreshToken(_ request: RefreshTokenRequest) -> AnyPublisher<AuthResponse, NetworkError> {
        return networkService.request(APIRequest.refreshToken(request), responseType: AuthResponse.self)
    }
    
    func updateProfile(_ request: UpdateProfileRequest) -> AnyPublisher<UserResponse, NetworkError> {
        return networkService.request(APIRequest.updateProfile(request), responseType: UserResponse.self)
    }
    
    func changePassword(_ request: ChangePasswordRequest) -> AnyPublisher<MessageResponse, NetworkError> {
        return networkService.request(APIRequest.changePassword(request), responseType: MessageResponse.self)
    }
    
    // MARK: - Items API
    func getItem(id: Int) -> AnyPublisher<ItemResponse, NetworkError> {
        return networkService.request(APIRequest.getItem(id: id), responseType: ItemResponse.self)
    }
    
    func deleteItem(id: Int) -> AnyPublisher<MessageResponse, NetworkError> {
        return networkService.request(APIRequest.deleteItem(id: id), responseType: MessageResponse.self)
    }
    
    func getItems() -> AnyPublisher<ItemsListResponse, NetworkError> {
        return networkService.request(APIRequest.getItems(), responseType: ItemsListResponse.self)
    }
    
    func createItem(_ request: CreateItemRequest) -> AnyPublisher<ItemResponse, NetworkError> {
        return networkService.request(APIRequest.createItem(request), responseType: ItemResponse.self)
    }
    
    func updateItem(id: Int, request: UpdateItemRequest) -> AnyPublisher<ItemResponse, NetworkError> {
        return networkService.request(APIRequest.updateItem(id, request), responseType: ItemResponse.self)
    }
    
        
        
    // MARK: - Helper Methods

    // MARK: - AI Recognition API
    func recognizeImage(_ imageData: Data, options: AIRecognitionOptions? = nil) -> AnyPublisher<AIRecognitionResponse, NetworkError> {
        print("🤖 [APIService] 开始AI识别请求")
        print("📷 [APIService] 图片大小: \(imageData.count) bytes")

        return networkService.request(APIRequest.recognizeImage(imageData, options), responseType: AIRecognitionResponse.self)
            .handleEvents(
                receiveOutput: { response in
                    print("✅ [APIService] AI识别成功")
                    if let data = response.data {
                        print("📊 [APIService] 识别到 \(data.items.count) 个物品")
                        print("⏱️ [APIService] 处理时间: \(data.processingTime)秒")
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    // 兼容性方法：返回AIRecognitionResult数组
    func recognizeImageLegacy(_ imageData: Data, options: AIRecognitionOptions? = nil) -> AnyPublisher<AIRecognitionResponseData, NetworkError> {
        return recognizeImage(imageData, options: options)
            .tryMap { response in
                guard let data = response.data else {
                    throw NetworkError.noData
                }

                let results = data.items.map { $0.toAIRecognitionResult() }
                let metadata = AIRecognitionMetadata(
                    imageSize: imageData.count,
                    processingTime: Int(data.processingTime * 1000), // 转换为毫秒
                    aiProvider: "AI识别服务"
                )

                return AIRecognitionResponseData(items: results, metadata: metadata)
            }
            .mapError { error -> NetworkError in
                if let networkError = error as? NetworkError {
                    return networkError
                } else {
                    return NetworkError.unknown(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    func getAIServiceStatus() -> AnyPublisher<AIServiceStatusResponse, NetworkError> {
        return networkService.request(APIRequest.getAIServiceStatus, responseType: AIServiceStatusResponse.self)
    }
    
    // MARK: - Feedback API
    func submitFeedback(_ feedbackData: FeedbackData) async throws -> MessageResponse {
        return try await withCheckedThrowingContinuation { continuation in
            networkService.request(APIRequest.submitFeedback(feedbackData), responseType: MessageResponse.self)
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
                        continuation.resume(returning: response)
                    }
                )
                .store(in: &self.cancellables)
        }
    }
    
    // MARK: - Locations API
    func getLocations() -> AnyPublisher<[Location], NetworkError> {
        return networkService.request(APIRequest.getLocations, responseType: [Location].self)
    }
    
    func getLocation(id: Int) -> AnyPublisher<Location, NetworkError> {
        return networkService.request(APIRequest.getLocation(id: id), responseType: Location.self)
    }
    
    func createLocation(_ request: CreateLocationRequest) -> AnyPublisher<Location, NetworkError> {
        return networkService.request(APIRequest.createLocation(request), responseType: Location.self)
    }
    
    func updateLocation(id: Int, request: UpdateLocationRequest) -> AnyPublisher<Location, NetworkError> {
        return networkService.request(APIRequest.updateLocation(id: id, request), responseType: Location.self)
    }
    
    func deleteLocation(id: Int) -> AnyPublisher<MessageResponse, NetworkError> {
        return networkService.request(APIRequest.deleteLocation(id: id), responseType: MessageResponse.self)
    }
    
    // MARK: - Sub Locations API
    func getSubLocations(locationId: Int) -> AnyPublisher<[SubLocation], NetworkError> {
        return networkService.request(APIRequest.getSubLocations(locationId: locationId), responseType: [SubLocation].self)
    }
    
    func createSubLocation(_ request: CreateSubLocationRequest) -> AnyPublisher<SubLocation, NetworkError> {
        return networkService.request(APIRequest.createSubLocation(request), responseType: SubLocation.self)
    }
    
    func updateSubLocation(id: Int, request: UpdateSubLocationRequest) -> AnyPublisher<SubLocation, NetworkError> {
        return networkService.request(APIRequest.updateSubLocation(id: id, request), responseType: SubLocation.self)
    }
    
    func deleteSubLocation(id: Int) -> AnyPublisher<MessageResponse, NetworkError> {
        return networkService.request(APIRequest.deleteSubLocation(id: id), responseType: MessageResponse.self)
    }
}

// MARK: - Request Types
struct CreateItemRequest: Codable {
    let name: String
    let category: ItemCategory
    let brand: String?
    let quantity: Double
    let unit: String
    let price: Double?
    let purchaseDate: Date?
    let productionDate: Date?
    let shelfLife: Int?
    let shelfLifeUnit: String?
    let expiryDate: Date?
    let location: String
    let subLocation: String?
    let notes: String?
    let images: [String]?
    let barcode: String?
    let tags: [String]?
    let consumptionRate: ConsumptionRate?
}

struct UpdateProfileRequest: Codable {
    let username: String?
    let email: String?
    let avatar: String?
}

struct ChangePasswordRequest: Codable {
    let currentPassword: String
    let newPassword: String
}

struct ItemResponse: Codable {
    let success: Bool
    let data: Item
    let message: String?
}


// MARK: - API Request Implementation
enum APIRequest: NetworkRequest {
    case login(LoginRequest)
    case register(RegisterRequest)
    case logout
    case refreshToken(RefreshTokenRequest)
    case updateProfile(UpdateProfileRequest)
    case changePassword(ChangePasswordRequest)
    case getItem(id: Int)
    case deleteItem(id: Int)
    case getItems(page: Int? = nil, limit: Int? = nil, category: Int? = nil, location: Int? = nil, search: String? = nil, status: String? = nil, sortBy: String? = nil, sortOrder: String? = nil)
    case createItem(CreateItemRequest)
    case updateItem(Int, UpdateItemRequest)
    
    // Locations
    case getLocations
    case getLocation(id: Int)
    case createLocation(CreateLocationRequest)
    case updateLocation(id: Int, UpdateLocationRequest)
    case deleteLocation(id: Int)
    
    // Sub Locations
    case getSubLocations(locationId: Int)
    case createSubLocation(CreateSubLocationRequest)
    case updateSubLocation(id: Int, UpdateSubLocationRequest)
    case deleteSubLocation(id: Int)
    case recognizeImage(Data, AIRecognitionOptions?)
    case getAIServiceStatus
    case submitFeedback(FeedbackData)
    
    var path: String {
        switch self {
        case .login:
            return "/auth/login"
        case .register:
            return "/auth/register"
        case .logout:
            return "/auth/logout"
        case .refreshToken:
            return "/auth/refresh"
        case .updateProfile:
            return "/users/profile"
        case .changePassword:
            return "/users/password"
        case .getItem(let id):
            return "/items/\(id)"
        case .deleteItem(let id):
            return "/items/\(id)"
        case .recognizeImage:
            return "/api/ai/recognize"
        case .getItems:
            return "/items"
        case .createItem:
            return "/items"
        case .updateItem(let id, _):
            return "/items/\(id)"
        case .getAIServiceStatus:
            return "/ai/status"
        case .submitFeedback:
            return "/feedback"
            
        // Locations
        case .getLocations:
            return "/locations"
        case .getLocation(let id):
            return "/locations/\(id)"
        case .createLocation:
            return "/locations"
        case .updateLocation(let id, _):
            return "/locations/\(id)"
        case .deleteLocation(let id):
            return "/locations/\(id)"
            
        // Sub Locations
        case .getSubLocations(let locationId):
            return "/locations/\(locationId)/sublocations"
        case .createSubLocation:
            return "/sublocations"
        case .updateSubLocation(let id, _):
            return "/sublocations/\(id)"
        case .deleteSubLocation(let id):
            return "/sublocations/\(id)"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .login, .register, .refreshToken, .createItem, .createLocation, .createSubLocation, .recognizeImage, .submitFeedback:
            return .POST
        case .updateProfile, .changePassword, .updateItem, .updateLocation, .updateSubLocation:
            return .PUT
        case .logout, .deleteItem, .deleteLocation, .deleteSubLocation:
            return .DELETE
        case .getItems, .getAIServiceStatus:
            return .GET
        default:
            return .GET
        }
    }
    
    var parameters: [String: Any]? {
        switch self {
        case .getItems(let page, let limit, let category, let location, let search, let status, let sortBy, let sortOrder):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            if let category = category { params["category"] = category }
            if let location = location { params["location"] = location }
            if let search = search { params["search"] = search }
            if let status = status { params["status"] = status }
            if let sortBy = sortBy { params["sortBy"] = sortBy }
            if let sortOrder = sortOrder { params["sortOrder"] = sortOrder }
            return params.isEmpty ? nil : params
        default:
            return nil
        }
    }
    
    var body: Data? {
        switch self {
        case .login(let request):
            return try? JSONEncoder().encode(request)
        case .register(let request):
            return try? JSONEncoder().encode(request)
        case .refreshToken(let request):
            return try? JSONEncoder().encode(request)
        case .updateProfile(let request):
            return try? JSONEncoder().encode(request)
        case .changePassword(let request):
            return try? JSONEncoder().encode(request)
        case .createItem(let request):
            return try? JSONEncoder().encode(request)
        case .updateItem(_, let request):
            return try? JSONEncoder().encode(request)
        case .createLocation(let request):
            return try? JSONEncoder().encode(request)
        case .updateLocation(_, let request):
            return try? JSONEncoder().encode(request)
        case .createSubLocation(let request):
            return try? JSONEncoder().encode(request)
        case .updateSubLocation(_, let request):
            return try? JSONEncoder().encode(request)
        case .recognizeImage:
            // AI识别请求的body由NetworkService处理，这里返回nil
            return nil
        case .submitFeedback(let feedbackData):
            return try? JSONEncoder().encode(feedbackData)
        default:
            return nil
        }
    }
    
    // 为recognizeImage生成multipart/form-data
    private func createMultipartFormData(imageData: Data, options: AIRecognitionOptions?) -> Data {
        let boundary = generateBoundary()
        var formData = Data()

        // 添加图片数据
        formData.append("--\(boundary)\r\n".data(using: .utf8)!)
        formData.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        formData.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        formData.append(imageData)
        formData.append("\r\n".data(using: .utf8)!)

        // 如果有选项，添加选项数据
        if let options = options,
           let optionsData = try? JSONEncoder().encode(options),
           let optionsString = String(data: optionsData, encoding: .utf8) {
            formData.append("--\(boundary)\r\n".data(using: .utf8)!)
            formData.append("Content-Disposition: form-data; name=\"options\"\r\n\r\n".data(using: .utf8)!)
            formData.append(optionsString.data(using: .utf8)!)
            formData.append("\r\n".data(using: .utf8)!)
        }

        // 结束边界
        formData.append("--\(boundary)--\r\n".data(using: .utf8)!)

        return formData
    }

    // 生成随机的boundary
    func generateBoundary() -> String {
        return "Boundary-\(UUID().uuidString.replacingOccurrences(of: "-", with: ""))"
    }

    // 获取image data - 用于NetworkService处理
    func getImageData() -> Data? {
        switch self {
        case .recognizeImage(let imageData, _):
            return imageData
        default:
            return nil
        }
    }

    // 获取recognition options - 用于NetworkService处理
    func getRecognitionOptions() -> AIRecognitionOptions? {
        switch self {
        case .recognizeImage(_, let options):
            return options
        default:
            return nil
        }
    }

    // 使用指定boundary创建multipart form data
    func createMultipartFormDataWithBoundary(imageData: Data, options: AIRecognitionOptions?, boundary: String) -> Data {
        var formData = Data()

        // 添加图片数据
        formData.append("--\(boundary)\r\n".data(using: .utf8)!)
        formData.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        formData.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        formData.append(imageData)
        formData.append("\r\n".data(using: .utf8)!)

        // 如果有选项，添加选项数据
        if let options = options,
           let optionsData = try? JSONEncoder().encode(options),
           let optionsString = String(data: optionsData, encoding: .utf8) {
            formData.append("--\(boundary)\r\n".data(using: .utf8)!)
            formData.append("Content-Disposition: form-data; name=\"options\"\r\n\r\n".data(using: .utf8)!)
            formData.append(optionsString.data(using: .utf8)!)
            formData.append("\r\n".data(using: .utf8)!)
        }

        // 结束边界
        formData.append("--\(boundary)--\r\n".data(using: .utf8)!)

        return formData
    }
    

    
    var headers: [String: String]? {
        var headers: [String: String] = [:]

        // 根据请求类型设置Content-Type
        switch self {
        case .recognizeImage:
            // AI识别请求使用multipart/form-data（boundary会在body创建时动态设置）
            headers["Accept"] = "application/json"
        default:
            // 其他请求使用JSON
            headers["Content-Type"] = "application/json"
            headers["Accept"] = "application/json"
        }

        // 对于需要认证的请求，添加Authorization头
        switch self {
        case .login, .register:
            // 登录和注册不需要认证头
            break
        default:
            // 其他所有请求都需要认证头
            if let token = TokenManager.shared.accessToken {
                headers["Authorization"] = "Bearer \(token)"
                print("🔑 [APIRequest] 添加认证头: Bearer \(token.prefix(20))...")
            } else {
                print("⚠️ [APIRequest] 没有可用的access token")
            }
        }

        return headers
    }
    
      
    var baseURL: String {
        return AppConfig.API.baseURL
    }
    
    var timeout: TimeInterval {
        return 30.0
    }
}
