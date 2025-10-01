//
//  TokenManager.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Security
import Combine

// MARK: - Keychain Helper
class KeychainHelper {
    static let shared = KeychainHelper()
    
    private init() {}
    
    private let service = "com.tun-ios.tokens"
    
    func save(_ data: Data, for key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // 删除现有项目
        SecItemDelete(query as CFDictionary)
        
        // 添加新项目
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func load(for key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess {
            return result as? Data
        }
        return nil
    }
    
    func delete(for key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess
    }
}

// MARK: - Token Manager
class TokenManager: ObservableObject {
    static let shared = TokenManager()
    
    private init() {
        print("🔐 [TokenManager] 开始初始化")
        loadTokensFromKeychain()
        print("🔐 [TokenManager] 初始化完成")
    }
    
    // MARK: - Published Properties
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    
    // MARK: - Private Properties
    private let keychain = KeychainHelper.shared
    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"
    private let userDataKey = "user_data"
    
    private var _accessToken: String?
    private var _refreshToken: String?
    private var tokenExpirationDate: Date?
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Public Properties
    var accessToken: String? {
        return _accessToken
    }
    
    var refreshToken: String? {
        return _refreshToken
    }
    
    var isTokenValid: Bool {
        // 必须同时有access token和有效的过期时间
        guard let accessToken = _accessToken, !accessToken.isEmpty,
              let expirationDate = tokenExpirationDate else {
            print("🔍 [TokenManager] Token无效: accessToken=\(_accessToken != nil ? "存在" : "不存在"), expirationDate=\(tokenExpirationDate != nil ? "存在" : "不存在")")
            return false
        }
        
        let isValid = Date() < expirationDate
        let timeUntilExpiry = expirationDate.timeIntervalSinceNow
        print("🔍 [TokenManager] Token有效性检查: \(isValid ? "有效" : "已过期"), 剩余时间: \(Int(timeUntilExpiry))秒")
        return isValid
    }
    
    var isTokenExpiringSoon: Bool {
        guard let expirationDate = tokenExpirationDate else {
            return false
        }
        // 如果token在5分钟内过期，认为即将过期
        return Date().addingTimeInterval(300) >= expirationDate
    }
    
    // MARK: - Token Management
    func saveTokens(accessToken: String, refreshToken: String? = nil, expiresIn: Int = 3600) {
        print("💾 [TokenManager] 开始保存tokens")
        print("🔑 [TokenManager] 访问令牌长度: \(accessToken.count)")
        print("🔄 [TokenManager] 刷新令牌: \(refreshToken != nil ? "有" : "无")")
        print("⏰ [TokenManager] 过期时间: \(expiresIn)秒")
        
        self._accessToken = accessToken
        self._refreshToken = refreshToken
        
        // 计算过期时间
        self.tokenExpirationDate = Date().addingTimeInterval(TimeInterval(expiresIn))
        print("📅 [TokenManager] Token过期时间: \(self.tokenExpirationDate!)")
        
        // 保存到Keychain
        if let accessTokenData = accessToken.data(using: .utf8) {
            let success = keychain.save(accessTokenData, for: accessTokenKey)
            print("💾 [TokenManager] Access Token保存到Keychain: \(success ? "成功" : "失败")")
        }
        
        if let refreshToken = refreshToken, let refreshTokenData = refreshToken.data(using: .utf8) {
            let success = keychain.save(refreshTokenData, for: refreshTokenKey)
            print("💾 [TokenManager] Refresh Token保存到Keychain: \(success ? "成功" : "失败")")
        }
        
        // 保存过期时间
        if let expirationDate = tokenExpirationDate {
            let expirationData = try? JSONEncoder().encode(expirationDate)
            if let data = expirationData {
                let success = keychain.save(data, for: "token_expiration")
                print("💾 [TokenManager] 过期时间保存到Keychain: \(success ? "成功" : "失败")")
            }
        }
        
        DispatchQueue.main.async {
            print("🔐 [TokenManager] 设置 isAuthenticated = true")
            self.isAuthenticated = true
            print("🔐 [TokenManager] isAuthenticated 已更新为: \(self.isAuthenticated)")
            print("✅ [TokenManager] Token保存流程完成")
        }
    }
    
    func saveUser(_ user: User) {
        print("👤 [TokenManager] 开始保存用户信息")
        print("📧 [TokenManager] 用户邮箱: \(user.email)")
        print("👤 [TokenManager] 用户名: \(user.username)")
        print("🆔 [TokenManager] 用户ID: \(user.id)")
        
        self.currentUser = user
        print("✅ [TokenManager] 用户信息已设置到currentUser")
        
        // 保存到UserDefaults
        if let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: "current_user")
            print("✅ [TokenManager] 用户信息已保存到UserDefaults")
        } else {
            print("❌ [TokenManager] 用户信息编码失败")
        }
        
        // 更新认证状态
        print("🔐 [TokenManager] 更新认证状态")
        DispatchQueue.main.async {
            self.isAuthenticated = true
            print("✅ [TokenManager] 认证状态已更新: \(self.isAuthenticated)")
        }
    }
    
    func clearTokens() {
        print("🗑️ [TokenManager] 开始清除tokens")
        
        self._accessToken = nil
        self._refreshToken = nil
        self.tokenExpirationDate = nil
        self.currentUser = nil
        print("🧹 [TokenManager] 内存中的tokens已清除")
        
        // 从Keychain删除
        let accessSuccess = keychain.delete(for: accessTokenKey)
        let refreshSuccess = keychain.delete(for: refreshTokenKey)
        let userSuccess = keychain.delete(for: userDataKey)
        let expirationSuccess = keychain.delete(for: "token_expiration")
        
        print("🗑️ [TokenManager] Keychain清除结果:")
        print("   - Access Token: \(accessSuccess ? "成功" : "失败")")
        print("   - Refresh Token: \(refreshSuccess ? "成功" : "失败")")
        print("   - 用户数据: \(userSuccess ? "成功" : "失败")")
        print("   - 过期时间: \(expirationSuccess ? "成功" : "失败")")
        
        DispatchQueue.main.async {
            print("🔐 [TokenManager] 设置 isAuthenticated = false")
            self.isAuthenticated = false
            print("✅ [TokenManager] Token清除流程完成")
        }
    }
    
    private func loadTokensFromKeychain() {
        print("🔐 [TokenManager] 开始从Keychain加载tokens")
        
        // 加载access token
        if let accessTokenData = keychain.load(for: accessTokenKey),
           let accessToken = String(data: accessTokenData, encoding: .utf8) {
            self._accessToken = accessToken
            print("🔐 [TokenManager] 成功加载access token")
        } else {
            print("🔐 [TokenManager] 未找到access token")
        }
        
        // 加载refresh token
        if let refreshTokenData = keychain.load(for: refreshTokenKey),
           let refreshToken = String(data: refreshTokenData, encoding: .utf8) {
            self._refreshToken = refreshToken
            print("🔐 [TokenManager] 成功加载refresh token")
        } else {
            print("🔐 [TokenManager] 未找到refresh token")
        }
        
        // 加载过期时间
        if let expirationData = keychain.load(for: "token_expiration"),
           let expirationDate = try? JSONDecoder().decode(Date.self, from: expirationData) {
            self.tokenExpirationDate = expirationDate
            print("🔐 [TokenManager] 成功加载token过期时间: \(expirationDate)")
        } else {
            print("🔐 [TokenManager] 未找到token过期时间")
        }
        
        // 加载用户数据
        if let userData = keychain.load(for: userDataKey),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            self.currentUser = user
            print("🔐 [TokenManager] 成功加载用户数据: \(user.username)")
        } else {
            print("🔐 [TokenManager] 未找到用户数据")
        }
        
        // 检查认证状态
        let hasToken = self._accessToken != nil
        let tokenValid = self.isTokenValid
        let authStatus = hasToken && tokenValid
        
        print("🔐 [TokenManager] 认证状态检查: hasToken=\(hasToken), tokenValid=\(tokenValid), final=\(authStatus)")
        
        DispatchQueue.main.async {
            self.isAuthenticated = authStatus
            print("🔐 [TokenManager] 设置isAuthenticated = \(authStatus)")
        }
    }
    
    // MARK: - Token Refresh
    func refreshTokenIfNeeded() -> AnyPublisher<Bool, Never> {
        print("🔄 [TokenManager] 检查是否需要刷新token")
        
        guard _refreshToken != nil else {
            print("❌ [TokenManager] 没有refresh token，无法刷新")
            return Just(false).eraseToAnyPublisher()
        }
        
        let hasValidToken = isTokenValid
        let isExpiringSoon = isTokenExpiringSoon
        
        print("🔍 [TokenManager] Token状态检查:")
        print("   - Token有效: \(hasValidToken)")
        print("   - 即将过期: \(isExpiringSoon)")
        
        if let expirationDate = tokenExpirationDate {
            let timeUntilExpiry = expirationDate.timeIntervalSinceNow
            print("   - 距离过期: \(Int(timeUntilExpiry))秒")
        }
        
        // 如果token还有效且不即将过期，不需要刷新
        if hasValidToken && !isExpiringSoon {
            print("✅ [TokenManager] Token仍然有效，无需刷新")
            return Just(true).eraseToAnyPublisher()
        }
        
        print("🔄 [TokenManager] 开始刷新token")
        return refreshTokens()
            .map { _ in 
                print("✅ [TokenManager] Token刷新成功")
                return true 
            }
            .catch { error in 
                print("❌ [TokenManager] Token刷新失败: \(error)")
                return Just(false) 
            }
            .eraseToAnyPublisher()
    }
    
    // 新增：强制刷新token的方法，用于401错误处理
    func forceRefreshToken() -> AnyPublisher<Bool, Never> {
        print("🔄 [TokenManager] 强制刷新token开始")
        print("🔍 [TokenManager] 当前accessToken存在: \(accessToken != nil)")
        print("🔍 [TokenManager] 当前refreshToken存在: \(refreshToken != nil)")
        
        guard let _ = refreshToken else {
            print("❌ [TokenManager] 没有refresh token，无法强制刷新")
            return Just(false).eraseToAnyPublisher()
        }
        
        print("🚀 [TokenManager] 开始调用refreshTokens方法")
        return refreshTokens()
            .map { _ in 
                print("✅ [TokenManager] 强制刷新token成功")
                return true
            }
            .catch { error in
                print("❌ [TokenManager] 强制刷新token失败: \(error)")
                return Just(false)
            }
            .eraseToAnyPublisher()
    }
    

    
    private func refreshTokens() -> AnyPublisher<AuthResponse, NetworkError> {
        print("🔄 [TokenManager] 开始执行token刷新")
        
        guard let refreshToken = _refreshToken else {
            print("❌ [TokenManager] 没有refresh token，刷新失败")
            return Fail(error: NetworkError.unauthorized)
                .eraseToAnyPublisher()
        }
        
        // 脱敏显示refresh token
        let maskedRefreshToken = String(refreshToken.prefix(10)) + "..."
        print("🔑 [TokenManager] 使用refresh token: \(maskedRefreshToken)")
        
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        let apiRequest = AuthAPIRequest.refreshToken(request)
        
        print("📡 [TokenManager] 发送token刷新请求到: \(apiRequest.baseURL)\(apiRequest.path)")
        
        return NetworkService.shared.request(apiRequest, responseType: AuthResponse.self)
            .handleEvents(
                receiveSubscription: { _ in
                    print("🚀 [TokenManager] Token刷新请求已发送")
                },
                receiveOutput: { [weak self] response in
                    print("📥 [TokenManager] 收到token刷新响应")
                    
                    if let authData = response.data {
                        print("✅ [TokenManager] 刷新成功，保存新的tokens")
                        
                        // 脱敏显示新token
                        let maskedNewToken = String(authData.token.prefix(10)) + "..."
                        print("🔑 [TokenManager] 新access token: \(maskedNewToken)")
                        
                        self?.saveTokens(
                            accessToken: authData.token,
                            refreshToken: authData.refreshToken,
                            expiresIn: authData.expiresIn ?? 3600
                        )
                        
                        self?.saveUser(authData.user)
                        print("💾 [TokenManager] 新tokens和用户数据已保存")
                    } else {
                        print("⚠️ [TokenManager] 响应中没有认证数据")
                    }
                }, 
                receiveCompletion: { [weak self] completion in
                    switch completion {
                    case .finished:
                        print("✅ [TokenManager] Token刷新流程完成")
                    case .failure(let error):
                        print("❌ [TokenManager] Token刷新失败: \(error)")
                        print("🧹 [TokenManager] 清除所有tokens")
                        // 刷新失败，清除所有token
                        self?.clearTokens()
                    }
                }
            )
            .eraseToAnyPublisher()
    }
    

    
    // MARK: - Auto Refresh Timer
    func startAutoRefreshTimer() {
        // 每5分钟检查一次token状态
        Timer.publish(every: 300, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.refreshTokenIfNeeded()
                    .sink { success in
                        if !success {
                            print("Token自动刷新失败")
                        }
                    }
                    .store(in: &self.cancellables)
            }
            .store(in: &self.cancellables)
    }
    
    // MARK: - Logout
    func logout() {
        // 可以在这里调用logout API
        clearTokens()
    }
}

// MARK: - Auth API Request
enum AuthAPIRequest: NetworkRequest {
    case refreshToken(RefreshTokenRequest)
    
    var path: String {
        switch self {
        case .refreshToken:
            return "/auth/refresh"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .refreshToken:
            return .POST
        }
    }
    
    var parameters: [String: Any]? {
        return nil
    }
    
    var body: Data? {
        switch self {
        case .refreshToken(let request):
            do {
                let encoder = JSONEncoder()
                encoder.keyEncodingStrategy = .convertToSnakeCase
                return try encoder.encode(request)
            } catch {
                print("❌ [AuthAPIRequest] 编码refresh token请求失败：\(error)")
                return nil
            }
        }
    }
    
    var headers: [String: String]? {
        return [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
    }
    
    var baseURL: String {
        // 使用配置的API地址
        return AppConfig.API.baseURL
    }
    
    var timeout: TimeInterval {
        return 30.0
    }
}
