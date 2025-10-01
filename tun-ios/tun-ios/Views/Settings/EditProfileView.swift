//
//  EditProfileView.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import SwiftUI

struct EditProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var username: String = ""
    @State private var email: String = ""
    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""
    
    @State private var isLoading = false
    @State private var showingSuccessAlert = false
    @State private var showingPasswordSection = false
    
    // 验证错误
    @State private var usernameError: String?
    @State private var emailError: String?
    @State private var currentPasswordError: String?
    @State private var newPasswordError: String?
    @State private var confirmPasswordError: String?
    
    var body: some View {
        NavigationView {
            Form {
                // 基本信息部分
                basicInfoSection
                
                // 密码修改部分
                passwordSection
                
                // 保存按钮
                saveSection
            }
            .navigationTitle("编辑个人信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                loadUserData()
            }
            .alert("保存成功", isPresented: $showingSuccessAlert) {
                Button("确定") {
                    dismiss()
                }
            } message: {
                Text("个人信息已更新")
            }
            .alert("保存失败", isPresented: .constant(authViewModel.errorMessage != nil)) {
                Button("确定") {
                    authViewModel.clearError()
                }
            } message: {
                if let errorMessage = authViewModel.errorMessage {
                    Text(errorMessage)
                }
            }
        }
    }
    
    private var basicInfoSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("用户名")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                TextField("请输入用户名", text: $username)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                
                if let usernameError = usernameError {
                    Text(usernameError)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("邮箱")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                TextField("请输入邮箱", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                
                if let emailError = emailError {
                    Text(emailError)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        } header: {
            Text("基本信息")
        }
    }
    
    private var passwordSection: some View {
        Section {
            Button(action: {
                showingPasswordSection.toggle()
            }) {
                HStack {
                    Text("修改密码")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: showingPasswordSection ? "chevron.up" : "chevron.down")
                        .foregroundColor(.secondary)
                }
            }
            
            if showingPasswordSection {
                VStack(alignment: .leading, spacing: 8) {
                    Text("当前密码")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    SecureField("请输入当前密码", text: $currentPassword)
                        .textFieldStyle(.roundedBorder)
                    
                    if let currentPasswordError = currentPasswordError {
                        Text(currentPasswordError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("新密码")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    SecureField("请输入新密码", text: $newPassword)
                        .textFieldStyle(.roundedBorder)
                    
                    if let newPasswordError = newPasswordError {
                        Text(newPasswordError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("确认新密码")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    SecureField("请再次输入新密码", text: $confirmPassword)
                        .textFieldStyle(.roundedBorder)
                    
                    if let confirmPasswordError = confirmPasswordError {
                        Text(confirmPasswordError)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
            }
        } header: {
            Text("安全设置")
        } footer: {
            if showingPasswordSection {
                Text("密码长度至少8位，包含字母和数字")
            }
        }
    }
    
    private var saveSection: some View {
        Section {
            Button(action: {
                Task {
                    await saveProfile()
                }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                    Text("保存")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
            }
            .disabled(isLoading || !isFormValid)
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var isFormValid: Bool {
        return usernameError == nil &&
               emailError == nil &&
               (!showingPasswordSection || (currentPasswordError == nil && newPasswordError == nil && confirmPasswordError == nil)) &&
               !username.isEmpty &&
               !email.isEmpty &&
               (!showingPasswordSection || (!currentPassword.isEmpty && !newPassword.isEmpty && !confirmPassword.isEmpty))
    }
    
    private func loadUserData() {
        if let user = authViewModel.user {
            username = user.username
            email = user.email
        }
    }
    
    @MainActor
    private func saveProfile() async {
        guard validateForm() else { return }
        
        isLoading = true
        
        do {
            // 更新基本信息
            try await authViewModel.updateProfile(
                username: username,
                email: email
            )
            
            // 如果需要修改密码
            if showingPasswordSection && !newPassword.isEmpty {
                try await authViewModel.changePassword(
                    currentPassword: currentPassword,
                    newPassword: newPassword
                )
            }
            
            showingSuccessAlert = true
            Logger.shared.info("个人信息更新成功")
            
        } catch {
            ErrorHandler.shared.handle(error, context: "更新个人信息")
            Logger.shared.error("更新个人信息失败", error: error)
        }
        
        isLoading = false
    }
    
    private func validateForm() -> Bool {
        var isValid = true
        
        // 验证用户名
        if username.isEmpty {
            usernameError = "请输入用户名"
            isValid = false
        } else if username.count > 50 {
            usernameError = "用户名不能超过50个字符"
            isValid = false
        } else {
            usernameError = nil
        }
        
        // 验证邮箱
        if email.isEmpty {
            emailError = "请输入邮箱"
            isValid = false
        } else if !isValidEmail(email) {
            emailError = "邮箱格式不正确"
            isValid = false
        } else {
            emailError = nil
        }
        
        // 如果显示密码部分，验证密码
        if showingPasswordSection {
            if currentPassword.isEmpty {
                currentPasswordError = "请输入当前密码"
                isValid = false
            } else {
                currentPasswordError = nil
            }
            
            if newPassword.isEmpty {
                newPasswordError = "请输入新密码"
                isValid = false
            } else if newPassword.count < 8 {
                newPasswordError = "密码长度至少8位"
                isValid = false
            } else if !isValidPassword(newPassword) {
                newPasswordError = "密码必须包含字母和数字"
                isValid = false
            } else {
                newPasswordError = nil
            }
            
            if confirmPassword.isEmpty {
                confirmPasswordError = "请确认新密码"
                isValid = false
            } else if confirmPassword != newPassword {
                confirmPasswordError = "两次输入的密码不一致"
                isValid = false
            } else {
                confirmPasswordError = nil
            }
        }
        
        return isValid
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func isValidPassword(_ password: String) -> Bool {
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        return hasLetter && hasNumber
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AuthViewModel())
}