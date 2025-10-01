//
//  RegisterView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI

struct RegisterView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @Environment(\.presentationMode) var presentationMode
    @FocusState private var focusedField: Field?
    @State private var showingTermsWebView = false
    @State private var showingPrivacyWebView = false
    
    enum Field {
        case username, email, password, confirmPassword
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerSection
                    
                    // Register Form
                    registerForm
                    
                    // Terms and Conditions
                    termsSection
                    
                    // Register Button
                    registerButton
                    
                    // Login Link
                    loginSection
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
            }
            .navigationTitle("注册")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .alert("注册失败", isPresented: .constant(authViewModel.errorMessage != nil)) {
            Button("确定") {
                authViewModel.clearError()
            }
        } message: {
            if let errorMessage = authViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onSubmit {
            handleSubmit()
        }
        .onChange(of: authViewModel.isAuthenticated, initial: false) { _, isAuthenticated in
            if isAuthenticated {
                presentationMode.wrappedValue.dismiss()
            }
        }
        .sheet(isPresented: $showingTermsWebView) {
            NavigationView {
                WebView(url: "https://example.com/terms")
                    .navigationTitle("用户协议")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("完成") {
                                showingTermsWebView = false
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showingPrivacyWebView) {
            NavigationView {
                WebView(url: "https://example.com/privacy")
                    .navigationTitle("隐私政策")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("完成") {
                                showingPrivacyWebView = false
                            }
                        }
                    }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "person.badge.plus")
                .font(.system(size: 50))
                .foregroundColor(.blue)
            
            Text("创建账户")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text("加入TUN，开始智能管理您的物品")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 20)
    }
    
    // MARK: - Register Form
    private var registerForm: some View {
        VStack(spacing: 16) {
            // Username Field
            VStack(alignment: .leading, spacing: 8) {
                Text("用户名")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("请输入用户名", text: $authViewModel.registerUsername)
                    .textFieldStyle(CustomTextFieldStyle())
                    .textContentType(.username)
                    .autocapitalization(.none)
                    .focused($focusedField, equals: .username)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                authViewModel.registerUsernameError != nil ? Color.red : 
                                focusedField == .username ? Color.blue : Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                
                if let error = authViewModel.registerUsernameError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                } else {
                    Text("3-20个字符，只能包含字母、数字和下划线")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text("邮箱")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                TextField("请输入邮箱地址", text: $authViewModel.registerEmail)
                    .textFieldStyle(CustomTextFieldStyle())
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .focused($focusedField, equals: .email)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                authViewModel.registerEmailError != nil ? Color.red : 
                                focusedField == .email ? Color.blue : Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                
                if let error = authViewModel.registerEmailError {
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
                
                SecureField("请输入密码", text: $authViewModel.registerPassword)
                    .textFieldStyle(CustomTextFieldStyle())
                    .textContentType(.newPassword)
                    .focused($focusedField, equals: .password)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                authViewModel.registerPasswordError != nil ? Color.red : 
                                focusedField == .password ? Color.blue : Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                
                if let error = authViewModel.registerPasswordError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                } else {
                    Text("至少8个字符，必须包含字母和数字")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Confirm Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("确认密码")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                SecureField("请再次输入密码", text: $authViewModel.confirmPassword)
                    .textFieldStyle(CustomTextFieldStyle())
                    .textContentType(.newPassword)
                    .focused($focusedField, equals: .confirmPassword)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                authViewModel.confirmPasswordError != nil ? Color.red : 
                                focusedField == .confirmPassword ? Color.blue : Color.gray.opacity(0.3),
                                lineWidth: 1
                            )
                    )
                
                if let error = authViewModel.confirmPasswordError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Terms Section
    private var termsSection: some View {
        Button(action: {
            authViewModel.acceptTerms.toggle()
        }) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: authViewModel.acceptTerms ? "checkmark.square.fill" : "square")
                    .foregroundColor(authViewModel.acceptTerms ? .blue : .gray)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("我已阅读并同意")
                        .font(.subheadline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Button("用户协议") {
                            showingTermsWebView = true
                        }
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        
                        Text("和")
                            .font(.subheadline)
                            .foregroundColor(.primary)
                        
                        Button("隐私政策") {
                            showingPrivacyWebView = true
                        }
                        .font(.subheadline)
                        .foregroundColor(.blue)
                    }
                }
                
                Spacer()
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Register Button
    private var registerButton: some View {
        Button(action: {
            authViewModel.register()
        }) {
            HStack {
                if authViewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Text("注册")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                authViewModel.isRegisterFormValid && !authViewModel.isLoading ? 
                Color.blue : Color.gray.opacity(0.5)
            )
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!authViewModel.isRegisterFormValid || authViewModel.isLoading)
    }
    
    // MARK: - Login Section
    private var loginSection: some View {
        HStack {
            Text("已有账户？")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button("立即登录") {
                presentationMode.wrappedValue.dismiss()
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.blue)
        }
        .padding(.top, 16)
    }
    
    // MARK: - Helper Methods
    private func handleSubmit() {
        switch focusedField {
        case .username:
            focusedField = .email
        case .email:
            focusedField = .password
        case .password:
            focusedField = .confirmPassword
        case .confirmPassword:
            if authViewModel.isRegisterFormValid {
                authViewModel.register()
            }
        case .none:
            break
        }
    }
}

// MARK: - Preview
struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView()
            .preferredColorScheme(.light)
        
        RegisterView()
            .preferredColorScheme(.dark)
    }
}