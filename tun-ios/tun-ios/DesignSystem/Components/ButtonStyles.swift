//
//  ButtonStyles.swift
//  tun-ios
//
//  Created by AI Assistant
//

import SwiftUI

// MARK: - 缩放按钮样式
struct ScaleButtonStyle: ButtonStyle {
    let scaleAmount: CGFloat
    let hapticFeedback: Bool
    
    init(scaleAmount: CGFloat = 0.95, hapticFeedback: Bool = true) {
        self.scaleAmount = scaleAmount
        self.hapticFeedback = hapticFeedback
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scaleAmount : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .onChange(of: configuration.isPressed, initial: false) { _, isPressed in
                if isPressed && hapticFeedback {
                    HapticFeedback.light()
                }
            }
    }
}

// Note: PrimaryButtonStyle and SecondaryButtonStyle are now defined in AppButtons.swift

// MARK: - 文本按钮样式
struct TextButtonStyle: ButtonStyle {
    let color: Color
    let isEnabled: Bool
    
    init(color: Color = AppColors.primary, isEnabled: Bool = true) {
        self.color = color
        self.isEnabled = isEnabled
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(isEnabled ? color : AppColors.textSecondary)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)
            .background(
                RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                    .fill(configuration.isPressed ? color.opacity(0.1) : Color.clear)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .disabled(!isEnabled)
            .onChange(of: configuration.isPressed, initial: false) { _, isPressed in
                if isPressed && isEnabled {
                    HapticFeedback.light()
                }
            }
    }
}

// Note: IconButtonStyle is now defined in AppButtons.swift

// MARK: - 卡片按钮样式
struct CardButtonStyle: ButtonStyle {
    let isEnabled: Bool
    
    init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: AppCornerRadius.large)
                    .fill(AppColors.surface)
                    .shadow(
                        color: AppColors.shadow.opacity(configuration.isPressed ? 0.05 : 0.1),
                        radius: configuration.isPressed ? 2 : 8,
                        x: 0,
                        y: configuration.isPressed ? 1 : 4
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .disabled(!isEnabled)
            .onChange(of: configuration.isPressed, initial: false) { _, isPressed in
                if isPressed && isEnabled {
                    HapticFeedback.light()
                }
            }
    }
}

// MARK: - 危险按钮样式
struct DestructiveButtonStyle: ButtonStyle {
    let isEnabled: Bool
    
    init(isEnabled: Bool = true) {
        self.isEnabled = isEnabled
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppCornerRadius.large)
                    .fill(isEnabled ? AppColors.error : AppColors.textSecondary)
                    .shadow(
                        color: (isEnabled ? AppColors.error : AppColors.textSecondary).opacity(0.3),
                        radius: configuration.isPressed ? 2 : 8,
                        x: 0,
                        y: configuration.isPressed ? 1 : 4
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .disabled(!isEnabled)
            .onChange(of: configuration.isPressed, initial: false) { _, isPressed in
                if isPressed && isEnabled {
                    HapticFeedback.warning()
                }
            }
    }
}

// MARK: - ButtonStyle扩展
extension ButtonStyle where Self == ScaleButtonStyle {
    static var scale: ScaleButtonStyle {
        ScaleButtonStyle()
    }
    
    static func scale(amount: CGFloat, haptic: Bool = true) -> ScaleButtonStyle {
        ScaleButtonStyle(scaleAmount: amount, hapticFeedback: haptic)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle {
        PrimaryButtonStyle()
    }
    
    static func primary(enabled: Bool) -> PrimaryButtonStyle {
        PrimaryButtonStyle()
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle {
        SecondaryButtonStyle()
    }
    
    static func secondary(enabled: Bool) -> SecondaryButtonStyle {
        SecondaryButtonStyle()
    }
}

extension ButtonStyle where Self == TextButtonStyle {
    static var text: TextButtonStyle {
        TextButtonStyle()
    }
    
    static func text(color: Color, enabled: Bool = true) -> TextButtonStyle {
        TextButtonStyle(color: color, isEnabled: enabled)
    }
}

extension ButtonStyle where Self == IconButtonStyle {
    static var icon: IconButtonStyle {
        IconButtonStyle()
    }
    
    static func icon(
        size: CGFloat = 44,
        backgroundColor: Color = AppColors.surface,
        foregroundColor: Color = AppColors.textPrimary,
        enabled: Bool = true
    ) -> IconButtonStyle {
        IconButtonStyle(size: size, backgroundColor: backgroundColor)
    }
}

extension ButtonStyle where Self == CardButtonStyle {
    static var card: CardButtonStyle {
        CardButtonStyle()
    }
    
    static func card(enabled: Bool) -> CardButtonStyle {
        CardButtonStyle(isEnabled: enabled)
    }
}

extension ButtonStyle where Self == DestructiveButtonStyle {
    static var destructive: DestructiveButtonStyle {
        DestructiveButtonStyle()
    }
    
    static func destructive(enabled: Bool) -> DestructiveButtonStyle {
        DestructiveButtonStyle(isEnabled: enabled)
    }
}

// MARK: - 预览
struct ButtonStyles_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 主要按钮
                Button("Primary Button") {
                    // Action
                }
                .buttonStyle(.primary)
                
                // 次要按钮
                Button("Secondary Button") {
                    // Action
                }
                .buttonStyle(.secondary)
                
                // 文本按钮
                Button("Text Button") {
                    // Action
                }
                .buttonStyle(.text)
                
                // 图标按钮
                Button {
                    // Action
                } label: {
                    Image(systemName: "heart")
                        .font(.title2)
                }
                .buttonStyle(.icon)
                
                // 卡片按钮
                Button {
                    // Action
                } label: {
                    VStack {
                        Image(systemName: "plus")
                            .font(.title)
                        Text("Add Item")
                            .font(.caption)
                    }
                    .padding()
                }
                .buttonStyle(.card)
                
                // 危险按钮
                Button("Delete") {
                    // Action
                }
                .buttonStyle(DestructiveButtonStyle())
                
                // 缩放按钮
                Button("Scale Button") {
                    // Action
                }
                .buttonStyle(.scale)
            }
            .padding()
        }
        .background(AppColors.background)
    }
}