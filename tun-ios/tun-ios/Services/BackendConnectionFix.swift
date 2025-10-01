//
//  BackendConnectionFix.swift
//  tun-ios
//
//  后端连接修复模块
//  Created by Assistant on 2025-01-19.
//

import Foundation

// MARK: - 后端连接测试工具
class BackendConnectionTester {
    static let shared = BackendConnectionTester()
    
    // 测试后端连接状态
    func testConnection(completion: @escaping (Bool, String) -> Void) {
        let url = URL(string: getBaseURL().replacingOccurrences(of: "/api", with: "/health"))!
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, "连接失败: \(error.localizedDescription)")
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        completion(true, "连接成功")
                    } else {
                        completion(false, "服务器响应错误: \(httpResponse.statusCode)")
                    }
                } else {
                    completion(false, "无效的响应")
                }
            }
        }
        task.resume()
    }
    
    // 获取当前配置的基础URL
    func getBaseURL() -> String {
        return AppConfig.API.baseURL
    }
    
    // 测试认证端点
    func testAuthEndpoint(completion: @escaping (Bool, String) -> Void) {
        let url = URL(string: getBaseURL() + "/auth/captcha")!
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(false, "认证端点测试失败: \(error.localizedDescription)")
                    return
                }
                
                if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        completion(true, "认证端点正常")
                    } else {
                        completion(false, "认证端点响应错误: \(httpResponse.statusCode)")
                    }
                } else {
                    completion(false, "无效的响应")
                }
            }
        }
        task.resume()
    }
}

// MARK: - 网络配置管理器
class NetworkConfigManager {
    static let shared = NetworkConfigManager()
    
    // 当前环境配置
    enum Environment {
        case development
        case staging
        case production
        
        var baseURL: String {
            return AppConfig.API.baseURL
        }
        
        var name: String {
            switch self {
            case .development: return "开发环境"
            case .staging: return "测试环境"
            case .production: return "生产环境"
            }
        }
    }
    
    // 获取当前环境
    var currentEnvironment: Environment {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }
    
    // 检查网络可达性
    func checkNetworkReachability(completion: @escaping (Bool) -> Void) {
        let url = URL(string: currentEnvironment.baseURL)!
        
        let task = URLSession.shared.dataTask(with: url) { _, response, error in
            DispatchQueue.main.async {
                completion(error == nil && response != nil)
            }
        }
        task.resume()
    }
}

// MARK: - API端点验证工具
class APIEndpointValidator {
    static let shared = APIEndpointValidator()
    
    // 验证所有关键API端点
    func validateEndpoints(completion: @escaping ([String: Bool]) -> Void) {
        let baseURL = NetworkConfigManager.shared.currentEnvironment.baseURL
        var results: [String: Bool] = [:]
        let dispatchGroup = DispatchGroup()
        
        // 需要验证的端点
        let endpoints = [
            "health": "/health",
            "auth_captcha": "/auth/captcha",
            "items": "/items",
            "locations": "/locations",
            "ai_status": "/ai/status"
        ]
        
        for (name, path) in endpoints {
            dispatchGroup.enter()
            
            guard let url = URL(string: baseURL + path) else {
                results[name] = false
                dispatchGroup.leave()
                continue
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Accept")
            
            let task = URLSession.shared.dataTask(with: request) { _, response, error in
                defer { dispatchGroup.leave() }
                
                if let httpResponse = response as? HTTPURLResponse {
                    results[name] = (200...299).contains(httpResponse.statusCode)
                } else {
                    results[name] = false
                }
            }
            task.resume()
        }
        
        dispatchGroup.notify(queue: .main) {
            completion(results)
        }
    }
}

// MARK: - 连接问题诊断器
class ConnectionDiagnostic {
    static let shared = ConnectionDiagnostic()
    
    // 诊断连接问题
    func diagnoseConnection(completion: @escaping (String) -> Void) {
        var diagnosticReport = "=== 连接诊断报告 ===\n\n"
        
        // 1. 检查基础连接
        diagnosticReport += "1. 基础连接测试...\n"
        BackendConnectionTester.shared.testConnection { success, message in
            diagnosticReport += "   结果: \(message)\n\n"
            
            // 2. 检查认证端点
            diagnosticReport += "2. 认证端点测试...\n"
            BackendConnectionTester.shared.testAuthEndpoint { success, message in
                diagnosticReport += "   结果: \(message)\n\n"
                
                // 3. 检查API端点
                diagnosticReport += "3. API端点验证...\n"
                APIEndpointValidator.shared.validateEndpoints { results in
                    for (endpoint, isValid) in results {
                        let status = isValid ? "✅ 正常" : "❌ 失败"
                        diagnosticReport += "   \(endpoint): \(status)\n"
                    }
                    
                    // 4. 环境信息
                    diagnosticReport += "\n4. 环境信息:\n"
                    let env = NetworkConfigManager.shared.currentEnvironment
                    diagnosticReport += "   当前环境: \(env.name)\n"
                    diagnosticReport += "   基础URL: \(env.baseURL)\n"
                    
                    completion(diagnosticReport)
                }
            }
        }
    }
}