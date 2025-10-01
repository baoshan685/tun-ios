//
//  ConstraintFix.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-19.
//  UI约束冲突修复模块
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - 约束冲突修复扩展
extension View {
    /// 修复TextField约束冲突问题
    func fixTextFieldConstraints() -> some View {
        #if canImport(UIKit)
        let backgroundColor = Color(.systemGray6)
        #else
        let backgroundColor = Color.gray.opacity(0.1)
        #endif
        
        return self
            .textFieldStyle(.roundedBorder)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .font(.body)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.clear, lineWidth: 1) // 清除边框避免约束冲突
            )
    }
    
    /// 修复SecureField约束冲突问题
    func fixSecureFieldConstraints() -> some View {
        #if canImport(UIKit)
        let backgroundColor = Color(.systemGray6)
        #else
        let backgroundColor = Color.gray.opacity(0.1)
        #endif
        
        return self
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .font(.body)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.clear, lineWidth: 1)
            )
    }
    
    /// 修复键盘弹出时的约束冲突
    func fixKeyboardConstraints() -> some View {
        self
            .ignoresSafeArea(.keyboard, edges: .bottom) // 忽略键盘安全区域
            .animation(.easeInOut(duration: 0.2), value: false) // 减少动画冲突
    }
    
    /// 修复TabView中的约束冲突
    func fixTabViewConstraints() -> some View {
        self
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .edgesIgnoringSafeArea(.bottom)
    }
}

// MARK: - 约束冲突监控器
class ConstraintMonitor: ObservableObject {
    @Published var constraintViolations: [String] = []
    
    init() {
        // 监控约束冲突
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("UIViewAlertForUnsatisfiableConstraints"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.logConstraintViolation()
        }
    }
    
    private func logConstraintViolation() {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .long)
        let violation = "[\(timestamp)] 检测到约束冲突"
        constraintViolations.append(violation)
        
        // 限制日志数量
        if constraintViolations.count > 10 {
            constraintViolations.removeFirst()
        }
        
        print("🚨 约束冲突警告: \(violation)")
    }
    
    func clearViolations() {
        constraintViolations.removeAll()
    }
}

// MARK: - 改进的TextField样式
struct ImprovedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        #if canImport(UIKit)
        let backgroundColor = Color(.systemGray6)
        #else
        let backgroundColor = Color.gray.opacity(0.1)
        #endif
        
        return configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
            )
            .font(.body)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
            .textFieldStyle(.plain) // 使用plain样式避免冲突
    }
}

// MARK: - 改进的SecureField样式
struct ImprovedSecureFieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        #if canImport(UIKit)
        let backgroundColor = Color(.systemGray6)
        #else
        let backgroundColor = Color.gray.opacity(0.1)
        #endif
        
        return content
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(backgroundColor)
            )
            .font(.body)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
    }
}

// MARK: - 便捷扩展
extension View {
    func improvedTextFieldStyle() -> some View {
        self.textFieldStyle(ImprovedTextFieldStyle())
    }
    
    func improvedSecureFieldStyle() -> some View {
        self.modifier(ImprovedSecureFieldStyle())
    }
}

// MARK: - 预览
struct ConstraintFix_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            TextField("用户名", text: .constant(""))
                .improvedTextFieldStyle()
            
            SecureField("密码", text: .constant(""))
                .improvedSecureFieldStyle()
            
            TextField("邮箱", text: .constant(""))
                .fixTextFieldConstraints()
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}