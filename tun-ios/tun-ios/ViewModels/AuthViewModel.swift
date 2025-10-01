//
//  AuthViewModel.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Combine
import SwiftUI

// Type alias for compatibility
typealias AuthenticationManager = AuthViewModel

// MARK: - Auth View Model
class AuthViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    
    // Login Form
    @Published var loginEmail = ""
    @Published var loginPassword = ""
    @Published var rememberMe = false
    
    // Register Form
    @Published var registerUsername = ""
    @Published var registerEmail = ""
    @Published var registerPassword = ""
    @Published var confirmPassword = ""
    @Published var acceptTerms = false
    
    // Validation
    @Published var loginEmailError: String?
    @Published var loginPasswordError: String?
    @Published var registerUsernameError: String?
    @Published var registerEmailError: String?
    @Published var registerPasswordError: String?
    @Published var confirmPasswordError: String?
    
    // MARK: - Private Properties
    private let apiService = APIService.shared
    private let tokenManager = TokenManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    var isLoginFormValid: Bool {
        let emailValid = !loginEmail.isEmpty
        let passwordValid = !loginPassword.isEmpty
        let emailErrorFree = loginEmailError == nil
        let passwordErrorFree = loginPasswordError == nil
        
        print("🔍 [AuthViewModel] 表单验证详情:")
        print("📧 邮箱不为空: \(emailValid) (邮箱: '\(loginEmail)')")
        print("🔒 密码不为空: \(passwordValid) (密码长度: \(loginPassword.count))")
        print("✅ 邮箱无错误: \(emailErrorFree) (错误: \(loginEmailError ?? "无"))")
        print("✅ 密码无错误: \(passwordErrorFree) (错误: \(loginPasswordError ?? "无"))")
        
        let isValid = emailValid && passwordValid && emailErrorFree && passwordErrorFree
        print("🎯 [AuthViewModel] 最终表单验证结果: \(isValid)")
        
        return isValid
    }
    
    var isRegisterFormValid: Bool {
        return !registerUsername.isEmpty &&
               !registerEmail.isEmpty &&
               !registerPassword.isEmpty &&
               !confirmPassword.isEmpty &&
               acceptTerms &&
               registerUsernameError == nil &&
               registerEmailError == nil &&
               registerPasswordError == nil &&
               confirmPasswordError == nil
    }
    
    // MARK: - Initialization
    init() {
        print("🔐 [AuthViewModel] 开始初始化")
        setupBindings()
        observeAuthState()
        print("🔐 [AuthViewModel] 初始化完成，当前认证状态: \(isAuthenticated)")
    }
    
    private func setupBindings() {
        // Login email validation
        $loginEmail
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] email in
                self?.validateLoginEmail(email)
            }
            .store(in: &cancellables)
        
        // Login password validation
        $loginPassword
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] password in
                self?.validateLoginPassword(password)
            }
            .store(in: &cancellables)
        
        // Register username validation
        $registerUsername
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] username in
                self?.validateUsername(username)
            }
            .store(in: &cancellables)
        
        // Register email validation
        $registerEmail
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] email in
                self?.validateRegisterEmail(email)
            }
            .store(in: &cancellables)
        
        // Register password validation
        $registerPassword
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] password in
                self?.validateRegisterPassword(password)
            }
            .store(in: &cancellables)
        
        // Confirm password validation
        Publishers.CombineLatest($registerPassword, $confirmPassword)
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] password, confirmPassword in
                self?.validateConfirmPassword(password, confirmPassword)
            }
            .store(in: &cancellables)
    }
    
    private func observeAuthState() {
        tokenManager.$isAuthenticated
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isAuth in
                print("🔄 [AuthViewModel] TokenManager认证状态变化: \(isAuth)")
                print("🔐 [AuthViewModel] 接收到 TokenManager isAuthenticated 变化: \(isAuth)")
                self?.isAuthenticated = isAuth
                print("🔐 [AuthViewModel] AuthViewModel认证状态已同步: \(self?.isAuthenticated ?? false)")
                print("🔐 [AuthViewModel] AuthViewModel isAuthenticated 已更新为: \(self?.isAuthenticated ?? false)")
            }
            .store(in: &cancellables)
        
        tokenManager.$currentUser
            .receive(on: DispatchQueue.main)
            .assign(to: \.currentUser, on: self)
            .store(in: &cancellables)
    }
    
    // MARK: - Validation Methods
    private func validateLoginEmail(_ email: String) {
        if email.isEmpty {
            loginEmailError = nil
        } else if !isValidEmail(email) {
            loginEmailError = "请输入有效的邮箱地址"
        } else {
            loginEmailError = nil
        }
    }
    
    private func validateLoginPassword(_ password: String) {
        if password.isEmpty {
            loginPasswordError = nil
        } else if password.count < 6 {
            loginPasswordError = "密码至少需要6个字符"
        } else {
            loginPasswordError = nil
        }
    }
    
    private func validateUsername(_ username: String) {
        if username.isEmpty {
            registerUsernameError = nil
        } else if username.count < 3 {
            registerUsernameError = "用户名至少需要3个字符"
        } else if username.count > 20 {
            registerUsernameError = "用户名不能超过20个字符"
        } else if !isValidUsername(username) {
            registerUsernameError = "用户名只能包含字母、数字和下划线"
        } else {
            registerUsernameError = nil
        }
    }
    
    private func validateRegisterEmail(_ email: String) {
        if email.isEmpty {
            registerEmailError = nil
        } else if !isValidEmail(email) {
            registerEmailError = "请输入有效的邮箱地址"
        } else {
            registerEmailError = nil
        }
    }
    
    private func validateRegisterPassword(_ password: String) {
        if password.isEmpty {
            registerPasswordError = nil
        } else if password.count < 8 {
            registerPasswordError = "密码至少需要8个字符"
        } else if !isValidPassword(password) {
            registerPasswordError = "密码必须包含字母和数字"
        } else {
            registerPasswordError = nil
        }
    }
    
    private func validateConfirmPassword(_ password: String, _ confirmPassword: String) {
        if confirmPassword.isEmpty {
            confirmPasswordError = nil
        } else if password != confirmPassword {
            confirmPasswordError = "两次输入的密码不一致"
        } else {
            confirmPasswordError = nil
        }
    }
    
    // MARK: - Helper Methods
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func isValidUsername(_ username: String) -> Bool {
        let usernameRegex = "^[a-zA-Z0-9_]+$"
        let usernamePredicate = NSPredicate(format: "SELF MATCHES %@", usernameRegex)
        return usernamePredicate.evaluate(with: username)
    }
    
    private func isValidPassword(_ password: String) -> Bool {
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        return hasLetter && hasNumber
    }
    
    // MARK: - Auth Actions
    @MainActor
    func login() async {
        NSLog("🚀 [AuthViewModel] 开始登录流程")
        NSLog("📧 [AuthViewModel] 邮箱: %@", loginEmail)
        NSLog("🔒 [AuthViewModel] 密码长度: %d", loginPassword.count)
        NSLog("✅ [AuthViewModel] 表单验证状态: %@", isLoginFormValid ? "有效" : "无效")
        
        guard isLoginFormValid else {
            NSLog("❌ [AuthViewModel] 登录表单验证失败")
            return
        }
        
        NSLog("⏳ [AuthViewModel] 设置加载状态为true")
        isLoading = true
        errorMessage = nil
        
        do {
            NSLog("🌐 [AuthViewModel] 开始API调用")
            NSLog("📝 [AuthViewModel] 创建登录请求")
            let request = LoginRequest(
                email: loginEmail.trimmingCharacters(in: .whitespacesAndNewlines),
                password: loginPassword
            )
            
            // 使用异步方式处理 Publisher
            let response = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<AuthResponse, Error>) in
                apiService.login(request)
                    .sink(
                        receiveCompletion: { completion in
                            if case .failure(let error) = completion {
                                continuation.resume(throwing: error)
                            }
                        },
                        receiveValue: { response in
                            continuation.resume(returning: response)
                        }
                    )
                    .store(in: &cancellables)
            }
            
            NSLog("✅ [AuthViewModel] API调用成功，处理认证响应")
            if let authData = response.data {
                handleSuccessfulAuth(authData)
            } else {
                handleAuthError(NetworkError.serverError(500, "登录响应数据为空"))
            }
            
        } catch {
            NSLog("❌ [AuthViewModel] API调用失败: %@", error.localizedDescription)
            if let networkError = error as? NetworkError {
                handleAuthError(networkError)
            } else {
                handleAuthError(NetworkError.unknown(error))
            }
        }
        
        NSLog("⏳ [AuthViewModel] 设置加载状态为false")
        isLoading = false
        NSLog("🏁 [AuthViewModel] 登录流程结束")
    }
    
    func register() {
        guard isRegisterFormValid else {
            errorMessage = "请填写完整的注册信息"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let request = RegisterRequest(
            username: registerUsername.trimmingCharacters(in: .whitespacesAndNewlines),
            email: registerEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            password: registerPassword
        )
        
        apiService.register(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.handleAuthError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    self?.isLoading = false  // 重置加载状态
                    
                    if response.success, let authData = response.data {
                        self?.handleSuccessfulAuth(authData)
                    } else {
                        self?.errorMessage = response.message ?? "注册失败"
                    }
                    self?.clearRegisterForm()
                }
            )
            .store(in: &cancellables)
    }
    
    func logout() {
        isLoading = true
        
        apiService.logout()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    // 无论API调用是否成功，都清除本地token
                    self?.tokenManager.logout()
                    self?.clearAllForms()
                },
                receiveValue: { _ in
                    // API调用成功
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Helper Methods
    private func handleSuccessfulAuth(_ authData: AuthData) {
        NSLog("✅ [AuthViewModel] 处理成功认证")
        NSLog("🔑 [AuthViewModel] 访问令牌: %@...", String(authData.token.prefix(20)))
        NSLog("🔄 [AuthViewModel] 刷新令牌: %@...", String((authData.refreshToken ?? "").prefix(20)))
        NSLog("👤 [AuthViewModel] 用户信息: %@", authData.user.username)
        
        // 保存token
        NSLog("💾 [AuthViewModel] 保存令牌到TokenManager")
        tokenManager.saveTokens(
            accessToken: authData.token,
            refreshToken: authData.refreshToken ?? "",
            expiresIn: authData.expiresIn ?? 3600
        )
        
        // 保存用户信息
        NSLog("👤 [AuthViewModel] 保存用户信息")
        tokenManager.saveUser(authData.user)
        currentUser = authData.user
        
        // 更新认证状态
        NSLog("🔐 [AuthViewModel] 更新认证状态为true")
        isAuthenticated = true
        
        errorMessage = nil
        
        Logger.shared.info("用户登录成功: \(authData.user.username)")
        
        NSLog("🎉 [AuthViewModel] 登录成功，用户: %@", authData.user.username)
        NSLog("🔐 [AuthViewModel] 当前认证状态: %@", isAuthenticated ? "已认证" : "未认证")
        
        // 强制触发UI更新
        DispatchQueue.main.async {
            self.objectWillChange.send()
            NSLog("🔄 [AuthViewModel] 强制触发UI更新")
        }
    }
    
    private func handleAuthError(_ error: NetworkError) {
        print("❌ [AuthViewModel] 认证错误详情: \(error)")
        print("🌐 [AuthViewModel] 网络错误类型: \(error)")
        
        switch error {
        case .unauthorized:
            errorMessage = "用户名或密码错误"
            print("🔒 [AuthViewModel] 未授权访问")
        case .serverError(let code, let message):
            if code == 400 {
                errorMessage = message ?? "请求参数错误"
            } else if code == 409 {
                errorMessage = "用户已存在"
            } else {
                errorMessage = message ?? "服务器错误"
            }
            print("🖥️ [AuthViewModel] 服务器错误 \(code): \(message ?? "无详细信息")")
        case .networkUnavailable:
            errorMessage = "网络连接失败，请检查网络设置"
            print("📡 [AuthViewModel] 网络不可用")
        case .timeout:
            errorMessage = "请求超时，请重试"
            print("⏰ [AuthViewModel] 请求超时")
        default:
            errorMessage = error.localizedDescription
            print("❓ [AuthViewModel] 其他网络错误: \(error.localizedDescription)")
        }
        
        print("📝 [AuthViewModel] 错误消息已设置: \(errorMessage ?? "无")")
    }
    
    private func clearLoginForm() {
        loginEmail = ""
        loginPassword = ""
        loginEmailError = nil
        loginPasswordError = nil
    }
    
    private func clearRegisterForm() {
        registerUsername = ""
        registerEmail = ""
        registerPassword = ""
        confirmPassword = ""
        acceptTerms = false
        registerUsernameError = nil
        registerEmailError = nil
        registerPasswordError = nil
        confirmPasswordError = nil
    }
    
    private func clearAllForms() {
        clearLoginForm()
        clearRegisterForm()
        errorMessage = nil
    }
    
    // MARK: - Form Reset
    func resetLoginForm() {
        clearLoginForm()
        errorMessage = nil
    }
    
    func resetRegisterForm() {
        clearRegisterForm()
        errorMessage = nil
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Test Methods
    @MainActor
    func testLogin(email: String = "noin@170.com", password: String = "123456") async {
        NSLog("🧪 [AuthViewModel] 开始测试登录")
        NSLog("📧 [AuthViewModel] 测试邮箱: %@", email)
        NSLog("🔒 [AuthViewModel] 测试密码: %@", password)
        
        // 设置测试数据
        loginEmail = email
        loginPassword = password
        
        NSLog("📝 [AuthViewModel] 测试数据已设置")
        NSLog("✅ [AuthViewModel] 表单验证状态: %@", isLoginFormValid ? "有效" : "无效")
        
        // 等待一下让验证完成
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5秒
        
        NSLog("🚀 [AuthViewModel] 开始执行登录")
        await login()
        NSLog("🏁 [AuthViewModel] 测试登录完成")
    }
    
    
    // MARK: - User Profile Management
    var user: User? {
        return currentUser
    }
    
    @MainActor
    func updateProfile(username: String, email: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let updateData = UpdateProfileRequest(
                username: username,
                email: email,
                avatar: currentUser?.avatar
            )
            
            // 使用异步方式处理 Publisher
            let updatedUserResponse = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<UserResponse, Error>) in
                apiService.updateProfile(updateData)
                    .sink(
                        receiveCompletion: { completion in
                            if case .failure(let error) = completion {
                                continuation.resume(throwing: error)
                            }
                        },
                        receiveValue: { response in
                            continuation.resume(returning: response)
                        }
                    )
                    .store(in: &cancellables)
            }
            
            // 更新本地用户信息
            currentUser = updatedUserResponse.data
            
            Logger.shared.info("用户信息更新成功")
            
        } catch let error as NetworkError {
            handleAuthError(error)
            throw error
        } catch {
            let networkError = NetworkError.unknown(error)
            handleAuthError(networkError)
            throw networkError
        }
        
        isLoading = false
    }
    
    @MainActor
    func changePassword(currentPassword: String, newPassword: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let changePasswordData = ChangePasswordRequest(
                currentPassword: currentPassword,
                newPassword: newPassword
            )
            
            // 使用异步方式处理 Publisher
            _ = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                apiService.changePassword(changePasswordData)
                    .sink(
                        receiveCompletion: { completion in
                            if case .failure(let error) = completion {
                                continuation.resume(throwing: error)
                            } else {
                                continuation.resume(returning: ())
                            }
                        },
                        receiveValue: { response in
                            continuation.resume(returning: ())
                        }
                    )
                    .store(in: &cancellables)
            }
            
            Logger.shared.info("密码修改成功")
            
        } catch let error as NetworkError {
            handleAuthError(error)
            throw error
        } catch {
            let networkError = NetworkError.unknown(error)
            handleAuthError(networkError)
            throw networkError
        }

        isLoading = false
    }
}

