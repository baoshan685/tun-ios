//
//  ErrorHandler.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import SwiftUI
import Combine

// MARK: - API Error
enum APIError: Error, LocalizedError {
    case invalidRequest
    case invalidResponse
    case serverError(Int)
    case rateLimitExceeded
    case maintenanceMode
    case tokenExpired
    case imageTooSmall
    case imageFormatUnsupported
    case fileSizeExceeded
    case aiServiceUnavailable
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidRequest:
            return "无效的API请求"
        case .invalidResponse:
            return "无效的API响应"
        case .serverError(let code):
            return "API服务器错误 (\(code))"
        case .rateLimitExceeded:
            return "API请求频率超限"
        case .maintenanceMode:
            return "API维护中"
        case .tokenExpired:
            return "Token已过期，请重新登录"
        case .imageTooSmall:
            return "图片尺寸太小，请使用更大的图片"
        case .imageFormatUnsupported:
            return "不支持的图片格式，请使用JPEG、PNG或WebP格式"
        case .fileSizeExceeded:
            return "文件大小超过限制，最大支持10MB"
        case .aiServiceUnavailable:
            return "AI识别服务暂时不可用，请稍后重试"
        case .unknown:
            return "未知API错误"
        }
    }
}

/// 应用错误类型
enum DataError: Error, LocalizedError {
    case encodingFailed(String)
    case decodingFailed(String)
    case invalidFormat(String)
    case corruptedData(String)
    
    var errorDescription: String? {
        switch self {
        case .encodingFailed(let message):
            return "数据编码失败: \(message)"
        case .decodingFailed(let message):
            return "数据解码失败: \(message)"
        case .invalidFormat(let message):
            return "数据格式无效: \(message)"
        case .corruptedData(let message):
            return "数据损坏: \(message)"
        }
    }
}

enum AuthError: Error, LocalizedError {
    case tokenExpired
    case invalidCredentials
    case unauthorized
    case accountLocked
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .tokenExpired:
            return "登录已过期，请重新登录"
        case .invalidCredentials:
            return "用户名或密码错误"
        case .unauthorized:
            return "没有访问权限"
        case .accountLocked:
            return "账户已被锁定"
        case .unknown:
            return "认证错误"
        }
    }
}

enum AppError: Error, LocalizedError {
    case network(NetworkError)
    case auth(AuthError)
    case data(DataError)
    case api(String)
    case database(String)
    case ai(String)
    case file(String)
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .network(let error):
            return error.errorDescription
        case .auth(let error):
            return error.errorDescription
        case .data(let error):
            return error.errorDescription
        case .api(let message):
            return "API错误: \(message)"
        case .database(let message):
            return "数据库错误: \(message)"
        case .ai(let message):
            return "AI识别错误: \(message)"
        case .file(let message):
            return "文件错误: \(message)"
        case .unknown(let message):
            return "未知错误: \(message)"
        }
    }
    
    var isRecoverable: Bool {
        switch self {
        case .network(let error):
            switch error {
            case .networkUnavailable, .timeout:
                return true
            default:
                return false
            }
        case .auth(let error):
            switch error {
            case .tokenExpired:
                return true
            default:
                return false
            }
        case .data:
            return false
        case .api, .database, .ai, .file, .unknown:
            return false
        }
    }
}

/// 错误处理器
class ErrorHandler: ObservableObject {
    static let shared = ErrorHandler()
    
    @Published var currentError: AppError?
    @Published var isShowingError = false
    
    private let logger = Logger.shared
    private var errorQueue: [AppError] = []
    private let maxErrorQueueSize = 10
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    // MARK: - 错误处理
    
    /// 处理错误
    func handle(_ error: Error, context: String? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        let appError = convertToAppError(error, context: context)
        
        // 记录错误日志
        logger.error("Error handled: \(appError.localizedDescription)", 
                    error: error, 
                    file: file, 
                    function: function, 
                    line: line)
        
        // 添加到错误队列
        addToErrorQueue(appError)
        
        // 显示错误
        DispatchQueue.main.async {
            self.showError(appError)
        }
        
        // 发送错误通知
        NotificationCenter.default.post(
            name: .errorOccurred,
            object: appError,
            userInfo: ["context": context ?? "Unknown"]
        )
    }
    
    /// 处理网络错误
    func handleNetworkError(_ error: Error, request: URLRequest? = nil) {
        let networkError = error as? NetworkError ?? NetworkError.unknown(error)
        let context = request?.url?.absoluteString ?? "Unknown URL"
        
        logger.logNetworkResponse(nil, data: nil, error: error)
        handle(networkError, context: "Network: \(context)")
    }
    
    /// 处理API错误
    func handleAPIError(_ error: APIError, endpoint: String? = nil) {
        let context = endpoint.map { "API: \($0)" } ?? "API"
        handle(error, context: context)
    }
    
    /// 处理数据库错误
    func handleDatabaseError(_ error: Error, operation: String? = nil) {
        let context = operation.map { "Database: \($0)" } ?? "Database"
        handle(error, context: context)
    }
    
    /// 处理AI识别错误
    func handleAIError(_ error: Error, type: String? = nil) {
        let context = type.map { "AI Recognition: \($0)" } ?? "AI Recognition"
        handle(error, context: context)
    }
    
    /// 处理认证错误
    func handleAuthError(_ error: Error) {
        handle(error, context: "Authentication")
        
        // 如果是认证失效，可能需要重新登录
        if let authError = error as? AuthError,
           case .tokenExpired = authError {
            NotificationCenter.default.post(name: .authTokenExpired, object: nil)
        }
    }
    
    /// 处理文件操作错误
    func handleFileError(_ error: Error, operation: String? = nil, filePath: String? = nil) {
        var context = "File Operation"
        if let operation = operation {
            context += ": \(operation)"
        }
        if let filePath = filePath {
            context += " (\(filePath))"
        }
        handle(error, context: context)
    }
    
    // MARK: - 错误显示
    
    /// 显示错误
    private func showError(_ error: AppError) {
        currentError = error
        isShowingError = true
    }
    
    /// 隐藏错误
    func hideError() {
        currentError = nil
        isShowingError = false
    }
    
    /// 显示下一个错误
    func showNextError() {
        guard !errorQueue.isEmpty else {
            hideError()
            return
        }
        
        let nextError = errorQueue.removeFirst()
        showError(nextError)
    }
    
    // MARK: - 错误队列管理
    
    private func addToErrorQueue(_ error: AppError) {
        errorQueue.append(error)
        
        // 限制队列大小
        if errorQueue.count > maxErrorQueueSize {
            errorQueue.removeFirst(errorQueue.count - maxErrorQueueSize)
        }
    }
    
    /// 清空错误队列
    func clearErrorQueue() {
        errorQueue.removeAll()
        hideError()
    }
    
    /// 获取错误队列大小
    var errorQueueSize: Int {
        return errorQueue.count
    }
    
    // MARK: - 错误转换
    
    private func convertToAppError(_ error: Error, context: String?) -> AppError {
        // 如果已经是AppError，直接返回
        if let appError = error as? AppError {
            return appError
        }
        
        // 根据错误类型转换
        switch error {
        case _ as URLError:
            return AppError.network(NetworkError.networkUnavailable)
        case let decodingError as DecodingError:
            return AppError.data(DataError.decodingFailed(decodingError.localizedDescription))
        case let encodingError as EncodingError:
            return AppError.data(DataError.encodingFailed(encodingError.localizedDescription))
        default:
            return AppError.unknown(error.localizedDescription)
        }
    }
    
    // MARK: - 错误恢复
    
    /// 尝试从错误中恢复
    func attemptRecovery(from error: AppError, completion: @escaping (Bool) -> Void) {
        switch error {
        case .network(let networkError):
            attemptNetworkRecovery(networkError, completion: completion)
        case .auth(let authError):
            attemptAuthRecovery(authError, completion: completion)
        case .data(let dataError):
            attemptDataRecovery(dataError, completion: completion)
        default:
            completion(false)
        }
    }
    
    private func attemptNetworkRecovery(_ error: NetworkError, completion: @escaping (Bool) -> Void) {
        switch error {
        case .networkUnavailable:
            // 检查网络连接
            NetworkMonitor.shared.checkConnection { isConnected in
                completion(isConnected)
            }
        case .timeout:
            // 可以重试
            completion(true)
        default:
            completion(false)
        }
    }
    
    private func attemptAuthRecovery(_ error: AuthError, completion: @escaping (Bool) -> Void) {
        switch error {
        case .tokenExpired:
            // 尝试刷新token
            // TODO: 需要实现refreshToken方法
            // TokenManager.shared.refreshToken()
            //     .sink(
            //         receiveCompletion: { completionResult in
            //             switch completionResult {
            //             case .finished:
            //                 completion(true)
            //             case .failure:
            //                 completion(false)
            //             }
            //         },
            //         receiveValue: { _ in }
            //     )
            //     .store(in: &cancellables)
            
            // 暂时返回false，直到实现TokenManager
            completion(false)
        default:
            completion(false)
        }
    }
    
    private func attemptDataRecovery(_ error: Error, completion: @escaping (Bool) -> Void) {
        // 尝试通用数据恢复策略
        if error.localizedDescription.contains("cache") {
            // 清除缓存
            // CacheManager.shared.clearAll()
            completion(true)
        } else {
            completion(false)
        }
    }
    
    // MARK: - 错误统计
    
    /// 获取错误统计信息
    func getErrorStatistics() -> ErrorStatistics {
        let logEntries = logger.getAllLogEntries()
        let errorEntries = logEntries.filter { $0.level == .error || $0.level == .critical }
        
        let grouped = Dictionary(grouping: errorEntries) { entry in
            // 从错误消息中提取错误类型
            if entry.message.contains("Network") {
                return "Network"
            } else if entry.message.contains("API") {
                return "API"
            } else if entry.message.contains("Database") {
                return "Database"
            } else if entry.message.contains("Auth") {
                return "Authentication"
            } else if entry.message.contains("AI") {
                return "AI Recognition"
            } else {
                return "Other"
            }
        }
        
        return ErrorStatistics(
            totalErrors: errorEntries.count,
            networkErrors: grouped["Network"]?.count ?? 0,
            apiErrors: grouped["API"]?.count ?? 0,
            databaseErrors: grouped["Database"]?.count ?? 0,
            authErrors: grouped["Authentication"]?.count ?? 0,
            aiErrors: grouped["AI Recognition"]?.count ?? 0,
            otherErrors: grouped["Other"]?.count ?? 0,
            lastErrorTime: errorEntries.last?.timestamp
        )
    }
}

// MARK: - 错误统计
struct ErrorStatistics {
    let totalErrors: Int
    let networkErrors: Int
    let apiErrors: Int
    let databaseErrors: Int
    let authErrors: Int
    let aiErrors: Int
    let otherErrors: Int
    let lastErrorTime: Date?
    
    var errorRate: Double {
        let totalLogs = Logger.shared.getAllLogEntries().count
        guard totalLogs > 0 else { return 0 }
        return Double(totalErrors) / Double(totalLogs)
    }
    
    var mostCommonErrorType: String {
        let errorCounts = [
            ("Network", networkErrors),
            ("API", apiErrors),
            ("Database", databaseErrors),
            ("Authentication", authErrors),
            ("AI Recognition", aiErrors),
            ("Other", otherErrors)
        ]
        
        return errorCounts.max(by: { $0.1 < $1.1 })?.0 ?? "None"
    }
}

// MARK: - SwiftUI集成
struct ErrorHandlerModifier: ViewModifier {
    @StateObject private var errorHandler = ErrorHandler.shared
    
    func body(content: Content) -> some View {
        content
            .alert("错误", isPresented: $errorHandler.isShowingError) {
                Button("确定") {
                    errorHandler.hideError()
                    errorHandler.showNextError()
                }
                
                if let error = errorHandler.currentError,
                   error.isRecoverable {
                    Button("重试") {
                        errorHandler.attemptRecovery(from: error) { success in
                            if success {
                                errorHandler.hideError()
                                errorHandler.showNextError()
                            }
                        }
                    }
                }
            } message: {
                if let error = errorHandler.currentError {
                    Text(error.localizedDescription)
                }
            }
    }
}

extension View {
    /// 添加错误处理
    func withErrorHandling() -> some View {
        modifier(ErrorHandlerModifier())
    }
}

// MARK: - 通知扩展
extension Notification.Name {
    static let errorOccurred = Notification.Name("errorOccurred")
    static let authTokenExpired = Notification.Name("authTokenExpired")
}

// MARK: - 便捷错误处理函数
func handleError(_ error: Error, context: String? = nil, file: String = #file, function: String = #function, line: Int = #line) {
    ErrorHandler.shared.handle(error, context: context, file: file, function: function, line: line)
}

func handleNetworkError(_ error: Error, request: URLRequest? = nil) {
    ErrorHandler.shared.handleNetworkError(error, request: request)
}

func handleAPIError(_ error: Error, endpoint: String? = nil) {
    ErrorHandler.shared.handle(error, context: "API Error at \(endpoint ?? "unknown endpoint")")
    }

func handleDatabaseError(_ error: Error, operation: String? = nil) {
    ErrorHandler.shared.handleDatabaseError(error, operation: operation)
}

func handleAIError(_ error: Error, type: String? = nil) {
    ErrorHandler.shared.handleAIError(error, type: type)
}

func handleAuthError(_ error: Error) {
    ErrorHandler.shared.handleAuthError(error)
}

func handleFileError(_ error: Error, operation: String? = nil, filePath: String? = nil) {
    ErrorHandler.shared.handleFileError(error, operation: operation, filePath: filePath)
}
