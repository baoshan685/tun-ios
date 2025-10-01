//
//  ForgotPasswordView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI

struct ForgotPasswordView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @Environment(\.presentationMode) var presentationMode
    @State private var email = ""
    @State private var isEmailSent = false
    @State private var countdown = 60
    @State private var timer: Timer?
    @FocusState private var isEmailFocused: Bool
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    headerSection
                    
                    if !isEmailSent {
                        // Email Input Form
                        emailForm
                        
                        // Send Button
                        sendButton
                    } else {
                        // Success Message
                        successSection
                        
                        // Resend Button
                        resendSection
                    }
                    
                    // Back to Login
                    backToLoginSection
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
            }
            .navigationTitle("重置密码")
            .navigationBarTitleDisplayMode(.large)
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .alert("发送失败", isPresented: .constant(authViewModel.errorMessage != nil)) {
            Button("确定") {
                authViewModel.clearError()
            }
        } message: {
            if let errorMessage = authViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: isEmailSent ? "envelope.badge.fill" : "lock.rotation")
                .font(.system(size: 50))
                .foregroundColor(.blue)
            
            Text(isEmailSent ? "邮件已发送" : "忘记密码")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(isEmailSent ? 
                 "我们已向您的邮箱发送了重置密码的链接，请查收邮件并按照指示操作。" : 
                 "请输入您的邮箱地址，我们将向您发送重置密码的链接。")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
        }
    }
    
    // MARK: - Email Form
    private var emailForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("邮箱地址")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            TextField("请输入您的邮箱地址", text: $email)
                .textFieldStyle(CustomTextFieldStyle())
                .keyboardType(.emailAddress)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .focused($isEmailFocused)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            isEmailFocused ? Color.blue : Color.gray.opacity(0.3),
                            lineWidth: 1
                        )
                )
            
            if !isValidEmail(email) && !email.isEmpty {
                Text("请输入有效的邮箱地址")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
    }
    
    // MARK: - Send Button
    private var sendButton: some View {
        Button(action: {
            sendResetEmail()
        }) {
            HStack {
                if authViewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Text("发送重置链接")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                isValidEmail(email) && !authViewModel.isLoading ? 
                Color.blue : Color.gray.opacity(0.5)
            )
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!isValidEmail(email) || authViewModel.isLoading)
    }
    
    // MARK: - Success Section
    private var successSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title3)
                
                Text("重置链接已发送到")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Text(email)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            
            VStack(spacing: 8) {
                Text("没有收到邮件？")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("• 请检查垃圾邮件文件夹")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("• 确认邮箱地址是否正确")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("• 邮件可能需要几分钟才能到达")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 8)
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .background(Color.blue.opacity(0.05))
        .cornerRadius(12)
    }
    
    // MARK: - Resend Section
    private var resendSection: some View {
        VStack(spacing: 12) {
            if countdown > 0 {
                Text("\(countdown)秒后可重新发送")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                Button(action: {
                    resendEmail()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("重新发送")
                    }
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                }
            }
            
            Button("更改邮箱地址") {
                isEmailSent = false
                countdown = 60
                timer?.invalidate()
            }
            .font(.subheadline)
            .foregroundColor(.blue)
        }
    }
    
    // MARK: - Back to Login Section
    private var backToLoginSection: some View {
        Button(action: {
            presentationMode.wrappedValue.dismiss()
        }) {
            HStack {
                Image(systemName: "arrow.left")
                Text("返回登录")
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.blue)
        }
        .padding(.top, 16)
    }
    
    // MARK: - Helper Methods
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func sendResetEmail() {
        // 模拟发送重置邮件的API调用
        authViewModel.isLoading = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            authViewModel.isLoading = false
            
            // 模拟成功发送
            if isValidEmail(email) {
                isEmailSent = true
                startCountdown()
            } else {
                authViewModel.errorMessage = "邮箱地址格式不正确"
            }
        }
    }
    
    private func resendEmail() {
        sendResetEmail()
    }
    
    private func startCountdown() {
        countdown = 60
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if countdown > 0 {
                countdown -= 1
            } else {
                timer?.invalidate()
            }
        }
    }
}

// MARK: - Preview
struct ForgotPasswordView_Previews: PreviewProvider {
    static var previews: some View {
        ForgotPasswordView()
            .preferredColorScheme(.light)
        
        ForgotPasswordView()
            .preferredColorScheme(.dark)
    }
}