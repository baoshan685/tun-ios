//
//  NetworkService.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Combine

// MARK: - Network Types
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
    case PATCH = "PATCH"
}

protocol NetworkRequest {
    var path: String { get }
    var method: HTTPMethod { get }
    var parameters: [String: Any]? { get }
    var body: Data? { get }
    var headers: [String: String]? { get }
    var timeout: TimeInterval { get }
}

extension NetworkRequest {
    var baseURL: String {
        // 使用配置的API地址
        return AppConfig.API.baseURL
    }
    
    var timeout: TimeInterval {
        return 30.0
    }
    
    // 移除默认的headers实现，让具体的请求类型自己处理headers
    // 这样可以避免与APIRequest的headers实现冲突
}

// MARK: - Network Error
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case encodingError(Error)
    case serverError(Int, String?)
    case unauthorized
    case networkUnavailable
    case timeout
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的URL"
        case .noData:
            return "没有数据"
        case .decodingError(let error):
            return "数据解析错误: \(error.localizedDescription)"
        case .encodingError(let error):
            return "数据编码错误: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "服务器错误 (\(code)): \(message ?? "未知错误")"
        case .unauthorized:
            return "未授权访问"
        case .networkUnavailable:
            return "网络不可用"
        case .timeout:
            return "请求超时"
        case .unknown(let error):
            return "未知错误: \(error.localizedDescription)"
        }
    }
}

// MARK: - Network Service
class NetworkService {
    static let shared = NetworkService()
    
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0
        config.timeoutIntervalForResource = 60.0
        
        self.session = URLSession(configuration: config)
        
        // Create date formatters directly
        let iso8601Formatter = DateFormatter()
        iso8601Formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        iso8601Formatter.timeZone = TimeZone(abbreviation: "UTC")
        
        let yyyyMMddFormatter = DateFormatter()
        yyyyMMddFormatter.dateFormat = "yyyy-MM-dd"
        
        let yyyyMMddHHmmFormatter = DateFormatter()
        yyyyMMddHHmmFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        
        let customFormatter1 = DateFormatter()
        customFormatter1.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let customFormatter2 = DateFormatter()
        customFormatter2.dateFormat = "yyyy/MM/dd HH:mm:ss"
        
        let customFormatter3 = DateFormatter()
        customFormatter3.dateFormat = "MM/dd/yyyy HH:mm:ss"
        
        let customFormatter4 = DateFormatter()
        customFormatter4.dateFormat = "dd/MM/yyyy HH:mm:ss"
        
        let customFormatter5 = DateFormatter()
        customFormatter5.dateFormat = "yyyy-MM-dd"
        
        let customFormatter6 = DateFormatter()
        customFormatter6.dateFormat = "yyyy/MM/dd"
        
        let customFormatter7 = DateFormatter()
        customFormatter7.dateFormat = "MM/dd/yyyy"
        
        let customFormatter8 = DateFormatter()
        customFormatter8.dateFormat = "dd/MM/yyyy"
        
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .custom({ decoder -> Date in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            
            // 支持多种日期格式
            let formatters: [DateFormatter] = [
                iso8601Formatter,
                yyyyMMddFormatter,
                yyyyMMddHHmmFormatter,
                customFormatter1,
                customFormatter2,
                customFormatter3,
                customFormatter4,
                customFormatter5,
                customFormatter6,
                customFormatter7,
                customFormatter8
            ]
            
            for formatter in formatters {
                if let date = formatter.date(from: dateString) {
                    return date
                }
            }
            
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode date string: " + dateString)
        })
        
        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601
    }
    
    func request<T: Codable>(_ request: NetworkRequest, responseType: T.Type) -> AnyPublisher<T, NetworkError> {
        return performRequest(request, responseType: responseType, isRetry: false)
    }
    
    private func performRequest<T: Codable>(_ request: NetworkRequest, responseType: T.Type, isRetry: Bool) -> AnyPublisher<T, NetworkError> {
        print("🌐 [NetworkService] 开始处理网络请求 (重试: \(isRetry))")
        print("📍 [NetworkService] 请求路径: \(request.path)")
        print("🔧 [NetworkService] 请求方法: \(request.method.rawValue)")
        
        // 构建URL，处理查询参数
        var urlComponents = URLComponents(string: request.baseURL + request.path)
        
        // 处理GET请求的查询参数
        if request.method == .GET, let parameters = request.parameters, !parameters.isEmpty {
            urlComponents?.queryItems = parameters.map { key, value in
                URLQueryItem(name: key, value: "\(value)")
            }
            print("🔍 [NetworkService] 添加查询参数: \(parameters)")
        }
        
        guard let url = urlComponents?.url else {
            print("❌ [NetworkService] URL构建失败: \(request.baseURL + request.path)")
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        print("🔗 [NetworkService] 完整URL: \(url.absoluteString)")
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.timeoutInterval = request.timeout
        
        // 设置headers
        if let headers = request.headers {
            print("📋 [NetworkService] 请求头数量: \(headers.count)")
            for (key, value) in headers {
                if key.lowercased() == "authorization" {
                    // 脱敏处理Authorization头
                    let maskedValue = value.count > 20 ? "\(value.prefix(20))..." : value
                    print("🔑 [NetworkService] Header: \(key) = \(maskedValue)")
                } else {
                    print("📄 [NetworkService] Header: \(key) = \(value)")
                }
                urlRequest.setValue(value, forHTTPHeaderField: key)
            }
        } else {
            print("📋 [NetworkService] 无请求头")
        }

        // 特殊处理multipart/form-data请求的Content-Type和body
        if let apiRequest = request as? APIRequest,
           case .recognizeImage = apiRequest {
            // 对于AI识别请求，需要同步处理Content-Type和body以确保boundary一致
            if let imageData = apiRequest.getImageData(),
               let options = apiRequest.getRecognitionOptions() {
                let boundary = apiRequest.generateBoundary()
                let contentType = "multipart/form-data; boundary=\(boundary)"
                urlRequest.setValue(contentType, forHTTPHeaderField: "Content-Type")

                // 使用相同的boundary创建body
                let body = apiRequest.createMultipartFormDataWithBoundary(
                    imageData: imageData,
                    options: options,
                    boundary: boundary
                )
                urlRequest.httpBody = body
                print("📄 [NetworkService] 设置multipart Content-Type: \(contentType)")
                print("📦 [NetworkService] 请求体已设置，大小: \(body.count) bytes")
            }
        } else {
            // 设置body（非GET请求）
            if request.method != .GET, let body = request.body {
                urlRequest.httpBody = body
                print("📦 [NetworkService] 请求体已设置，大小: \(body.count) bytes")
            }
        }
        
        print("🚀 [NetworkService] 发送网络请求")
        
        return session.dataTaskPublisher(for: urlRequest)
            .tryMap { data, response in
                print("📥 [NetworkService] 收到响应")
                
                guard !data.isEmpty else {
                    print("❌ [NetworkService] 响应数据为空")
                    throw NetworkError.noData
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    print("❌ [NetworkService] 无效的HTTP响应")
                    throw NetworkError.unknown(NSError())
                }
                
                print("📊 [NetworkService] 响应状态码: \(httpResponse.statusCode)")
                print("📦 [NetworkService] 响应数据大小: \(data.count) bytes")
                
                switch httpResponse.statusCode {
                case 200...299:
                    print("✅ [NetworkService] 请求成功")
                    // 调试日志 - 记录成功的响应
                    self.debugLog("Response received for \(request.path)", data: data)
                    return data
                case 401:
                    print("🔒 [NetworkService] 未授权访问")
                    // 打印响应内容以了解具体错误
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("📄 [NetworkService] 401响应内容: \(responseString)")
                    }
                    throw NetworkError.unauthorized
                case 400...499:
                    print("❌ [NetworkService] 客户端错误 \(httpResponse.statusCode)")
                    // 尝试解析错误响应以获取具体错误信息
                    if let errorMessage = self.parseErrorMessage(from: data) {
                        print("📄 [NetworkService] 错误详情: \(errorMessage)")
                        throw NetworkError.serverError(httpResponse.statusCode, errorMessage)
                    } else {
                        throw NetworkError.serverError(httpResponse.statusCode, "客户端错误")
                    }
                case 500...599:
                    print("🖥️ [NetworkService] 服务器错误 \(httpResponse.statusCode)")
                    throw NetworkError.serverError(httpResponse.statusCode, "服务器错误")
                default:
                    print("❓ [NetworkService] 未知状态码: \(httpResponse.statusCode)")
                    throw NetworkError.unknown(NSError())
                }
            }
            .decode(type: T.self, decoder: decoder)
            .catch { error -> AnyPublisher<T, NetworkError> in
                print("❌ [NetworkService] 请求处理错误: \(error)")
                
                // 处理401错误 - 尝试刷新token并重试
                if let networkError = error as? NetworkError, case .unauthorized = networkError {
                    print("🔄 [NetworkService] 检测到401错误，尝试刷新token")
                    
                    // 如果已经是重试请求，直接返回错误
                    if isRetry {
                        print("❌ [NetworkService] 重试后仍然401，返回未授权错误")
                        return Fail(error: NetworkError.unauthorized).eraseToAnyPublisher()
                    }
                    
                    // 尝试强制刷新token（401错误说明当前token已失效）
                    return TokenManager.shared.forceRefreshToken()
                        .flatMap { success -> AnyPublisher<T, NetworkError> in
                            if success {
                                print("✅ [NetworkService] Token强制刷新成功，重试请求")
                                // Token刷新成功，重试请求
                                return self.performRequest(request, responseType: responseType, isRetry: true)
                            } else {
                                print("❌ [NetworkService] Token强制刷新失败，返回未授权错误")
                                // Token刷新失败，返回未授权错误
                                return Fail(error: NetworkError.unauthorized).eraseToAnyPublisher()
                            }
                        }
                        .eraseToAnyPublisher()
                }
                
                // 处理其他错误
                if let decodingError = error as? DecodingError {
                    print("🔧 [NetworkService] JSON解码错误: \(decodingError)")
                    self.debugLog("JSON decoding error: \(decodingError)")
                    return Fail(error: NetworkError.decodingError(error)).eraseToAnyPublisher()
                }
                
                if let networkError = error as? NetworkError {
                    return Fail(error: networkError).eraseToAnyPublisher()
                } else {
                    print("💥 [NetworkService] 未知错误: \(error)")
                    return Fail(error: NetworkError.unknown(error)).eraseToAnyPublisher()
                }
            }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Debug Logging
    private func debugLog(_ message: String, data: Data? = nil) {
        #if DEBUG
        print("🔍 [NetworkService] \(message)")
        if let data = data {
            // 显示原始数据字符串
            if let rawString = String(data: data, encoding: .utf8) {
                print("📄 Raw Response: \(rawString.prefix(1000))") // 只显示前1000字符
            }
            
            // 尝试格式化JSON显示
            if let jsonString = try? JSONSerialization.jsonObject(with: data, options: []),
               let prettyData = try? JSONSerialization.data(withJSONObject: jsonString, options: .prettyPrinted),
               let prettyString = String(data: prettyData, encoding: .utf8) {
                print("📄 Formatted JSON: \(prettyString)")
            }
        }
        #endif
    }
    
    private func parseErrorMessage(from data: Data) -> String? {
        do {
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                // 尝试获取标准错误格式中的message字段
                if let message = json["message"] as? String {
                    return message
                }
                // 尝试获取error字段
                if let error = json["error"] as? String {
                    return error
                }
                // 如果有success字段且为false，尝试获取详细信息
                if let success = json["success"] as? Bool, !success {
                    if let message = json["message"] as? String {
                        return message
                    }
                }
            }
        } catch {
            print("❌ [NetworkService] 解析错误响应失败: \(error)")
        }
        return nil
    }
}
