//
//  LoginView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showingRegister = false
    @State private var showingForgotPassword = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Logo and Title
                    logoSection
                    
                    // Login Form
                    loginForm
                    
                    // Login Button
                    loginButton
                    
                    // Divider
                    dividerSection
                    
                    // Register Link
                    registerSection
                    
                    // Forgot Password
                    forgotPasswordSection
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
            }
            .navigationBarHidden(true)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        .alert("登录失败", isPresented: .constant(authViewModel.errorMessage != nil)) {
            Button("确定") {
                print("❌ [LoginView] 用户确认错误消息: \(authViewModel.errorMessage ?? "无")")
                authViewModel.clearError()
            }
        } message: {
            if let errorMessage = authViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onAppear {
            print("🔐 [LoginView] 页面出现，当前认证状态: \(authViewModel.isAuthenticated)")
        }
        .onChange(of: authViewModel.isAuthenticated, initial: false) { _, isAuth in
            print("🔄 [LoginView] 认证状态变化: \(isAuth)")
            if isAuth {
                print("✅ [LoginView] 登录成功，应该跳转到主页面")
            } else {
                print("❌ [LoginView] 认证失败或已登出")
            }
        }
        .onChange(of: authViewModel.errorMessage, initial: false) { _, errorMsg in
            if let error = errorMsg {
                print("❌ [LoginView] 错误消息更新: \(error)")
            } else {
                print("✅ [LoginView] 错误消息已清除")
            }
        }
        .onChange(of: authViewModel.isLoading, initial: false) { _, loading in
            print("⏳ [LoginView] 加载状态变化: \(loading)")
        }
        .sheet(isPresented: $showingRegister) {
            RegisterView()
        }
        .sheet(isPresented: $showingForgotPassword) {
            ForgotPasswordView()
        }
        .onSubmit {
            handleSubmit()
        }
    }
    
    // MARK: - Logo Section
    private var logoSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "cube.box.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("TUN")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("智能物品管理")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 20)
    }
    
    // MARK: - Login Form
    private var loginForm: some View {
        VStack(spacing: 16) {
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text("邮箱")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("请输入邮箱地址", text: $authViewModel.loginEmail)
                    .textFieldStyle(CustomTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .focused($focusedField, equals: .email)
                    .onChange(of: authViewModel.loginEmail, initial: false) { _, newValue in
                        print("📧 [LoginView] 邮箱输入变化: \(newValue)")
                        print("✅ [LoginView] 邮箱验证错误: \(authViewModel.loginEmailError ?? "无")")
                        print("🔍 [LoginView] 表单验证状态: \(authViewModel.isLoginFormValid)")
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                authViewModel.loginEmailError != nil ? Color.red : 
                                focusedField == .email ? Color.blue : Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                
                if let error = authViewModel.loginEmailError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            // Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("密码")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                SecureField("请输入密码", text: $authViewModel.loginPassword)
                    .textFieldStyle(CustomTextFieldStyle())
                    .textContentType(.password)
                    .focused($focusedField, equals: .password)
                    .onChange(of: authViewModel.loginPassword, initial: false) { _, newValue in
                        print("🔒 [LoginView] 密码输入变化，长度: \(newValue.count)")
                        print("✅ [LoginView] 密码验证错误: \(authViewModel.loginPasswordError ?? "无")")
                        print("🔍 [LoginView] 表单验证状态: \(authViewModel.isLoginFormValid)")
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                authViewModel.loginPasswordError != nil ? Color.red : 
                                focusedField == .password ? Color.blue : Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                
                if let error = authViewModel.loginPasswordError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            // Remember Me
            HStack {
                Button(action: {
                    authViewModel.rememberMe.toggle()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: authViewModel.rememberMe ? "checkmark.square.fill" : "square")
                            .foregroundColor(authViewModel.rememberMe ? .blue : .gray)
                        
                        Text("记住我")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                }
                
                Spacer()
            }
        }
    }
    
    // MARK: - Login Button
    private var loginButton: some View {
        Button(action: {
            print("🔘 [LoginView] 登录按钮被点击")
            print("📧 [LoginView] 当前邮箱: \(authViewModel.loginEmail)")
            print("🔒 [LoginView] 当前密码长度: \(authViewModel.loginPassword.count)")
            print("✅ [LoginView] 表单验证状态: \(authViewModel.isLoginFormValid)")
            print("⏳ [LoginView] 当前加载状态: \(authViewModel.isLoading)")
            print("🔐 [LoginView] 当前认证状态: \(authViewModel.isAuthenticated)")
            
            Task {
                await authViewModel.login()
            }
        }) {
            HStack {
                if authViewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Text("登录")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                authViewModel.isLoginFormValid && !authViewModel.isLoading ? 
                Color.blue : Color.gray.opacity(0.5)
            )
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!authViewModel.isLoginFormValid || authViewModel.isLoading)
    }
    
    // MARK: - Divider Section
    private var dividerSection: some View {
        HStack {
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.gray.opacity(0.3))
            
            Text("或")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
            
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.gray.opacity(0.3))
        }
    }
    
    // MARK: - Register Section
    private var registerSection: some View {
        Button(action: {
            showingRegister = true
        }) {
            Text("创建新账户")
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.clear)
                .foregroundColor(.blue)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.blue, lineWidth: 1)
                )
        }
    }
    
    // MARK: - Forgot Password Section
    private var forgotPasswordSection: some View {
        Button(action: {
            showingForgotPassword = true
        }) {
            Text("忘记密码？")
                .font(.subheadline)
                .foregroundColor(.blue)
        }
        .padding(.top, 8)
    }
    
    // MARK: - Helper Methods
    private func handleSubmit() {
        switch focusedField {
        case .email:
            focusedField = .password
        case .password:
            if authViewModel.isLoginFormValid {
                Task {
                    await authViewModel.login()
                }
            }
        case .none:
            break
        }
    }
}

// MARK: - Preview
struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .preferredColorScheme(.light)
        
        LoginView()
            .preferredColorScheme(.dark)
    }
}