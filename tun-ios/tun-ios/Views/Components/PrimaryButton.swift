//
//  PrimaryButton.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import SwiftUI

/// 主要按钮组件
/// 基于HTML高保真页面设计的按钮样式
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    let style: ButtonStyleType
    let size: ButtonSize
    let isEnabled: Bool
    let isLoading: Bool
    let icon: String?
    let iconPosition: IconPosition
    
    @State private var isPressed = false
    
    init(
        _ title: String,
        style: ButtonStyleType = .primary,
        size: ButtonSize = .medium,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        icon: String? = nil,
        iconPosition: IconPosition = .leading,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.action = action
        self.style = style
        self.size = size
        self.isEnabled = isEnabled
        self.isLoading = isLoading
        self.icon = icon
        self.iconPosition = iconPosition
    }
    
    var body: some View {
        Button(action: isEnabled && !isLoading ? action : {}) {
            HStack(spacing: AppSpacing.small) {
                if iconPosition == .leading {
                    iconView
                }
                
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style.foregroundColor))
                        .scaleEffect(0.8)
                } else {
                    Text(title)
                        .font(size.font)
                        .fontWeight(.medium)
                }
                
                if iconPosition == .trailing {
                    iconView
                }
            }
            .foregroundColor(style.foregroundColor)
            .padding(size.padding)
            .frame(minWidth: size.minWidth, minHeight: size.minHeight)
            .background(
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .fill(isEnabled ? style.backgroundColor : style.disabledBackgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: size.cornerRadius)
                            .stroke(
                                style.borderColor,
                                lineWidth: style.borderWidth
                            )
                    )
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .applyShadow(isPressed ? AppShadows.buttonPressed : style.shadowStyle)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isEnabled || isLoading)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
    
    @ViewBuilder
    private var iconView: some View {
        if let icon = icon {
            Image(systemName: icon)
                .font(size.iconFont)
        }
    }
}

// MARK: - Button Style Types

enum ButtonStyleType {
    case primary
    case secondary
    case tertiary
    case destructive
    case success
    case warning
    case ghost
    case outline
    
    var backgroundColor: Color {
        switch self {
        case .primary:
            return AppColors.primary
        case .secondary:
            return AppColors.secondary
        case .tertiary:
            return AppColors.surfaceSecondary
        case .destructive:
            return AppColors.error
        case .success:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .ghost:
            return Color.clear
        case .outline:
            return Color.clear
        }
    }
    
    var foregroundColor: Color {
        switch self {
        case .primary, .destructive, .success, .warning:
            return .white
        case .secondary:
            return AppColors.textPrimary
        case .tertiary:
            return AppColors.textSecondary
        case .ghost:
            return AppColors.primary
        case .outline:
            return AppColors.primary
        }
    }
    
    var disabledBackgroundColor: Color {
        switch self {
        case .ghost, .outline:
            return Color.clear
        default:
            return AppColors.surfaceSecondary
        }
    }
    
    var borderColor: Color {
        switch self {
        case .outline:
            return AppColors.primary
        case .tertiary:
            return AppColors.border
        default:
            return Color.clear
        }
    }
    
    var borderWidth: CGFloat {
        switch self {
        case .outline, .tertiary:
            return 1
        default:
            return 0
        }
    }
    
    var shadowStyle: ShadowStyle {
        switch self {
        case .primary:
            return AppShadows.button
        case .ghost, .outline:
            return AppShadows.none
        default:
            return AppShadows.small
        }
    }
}

// MARK: - Button Sizes

enum ButtonSize {
    case small
    case medium
    case large
    case xlarge
    
    var padding: EdgeInsets {
        switch self {
        case .small:
            return EdgeInsets(
                top: AppSpacing.xs,
                leading: AppSpacing.small,
                bottom: AppSpacing.xs,
                trailing: AppSpacing.small
            )
        case .medium:
            return EdgeInsets(
                top: AppSpacing.small,
                leading: AppSpacing.medium,
                bottom: AppSpacing.small,
                trailing: AppSpacing.medium
            )
        case .large:
            return EdgeInsets(
                top: AppSpacing.small + 4,
                leading: AppSpacing.medium + 8,
                bottom: AppSpacing.small + 4,
                trailing: AppSpacing.medium + 8
            )
        case .xlarge:
            return EdgeInsets(
                top: AppSpacing.small + 8,
                leading: AppSpacing.medium + 16,
                bottom: AppSpacing.small + 8,
                trailing: AppSpacing.medium + 16
            )
        }
    }
    
    var font: Font {
        switch self {
        case .small:
            return AppFonts.caption1()
        case .medium:
            return AppFonts.subheadline()
        case .large:
            return AppFonts.headline()
        case .xlarge:
            return AppFonts.title3()
        }
    }
    
    var iconFont: Font {
        switch self {
        case .small:
            return .system(size: 14, weight: .medium)
        case .medium:
            return .system(size: 16, weight: .medium)
        case .large:
            return .system(size: 18, weight: .medium)
        case .xlarge:
            return .system(size: 20, weight: .medium)
        }
    }
    
    var cornerRadius: CGFloat {
        switch self {
        case .small:
            return AppCornerRadius.small
        case .medium, .large, .xlarge:
            return AppCornerRadius.button
        }
    }
    
    var minWidth: CGFloat {
        switch self {
        case .small:
            return 60
        case .medium:
            return 80
        case .large:
            return 120
        case .xlarge:
            return 160
        }
    }
    
    var minHeight: CGFloat {
        switch self {
        case .small:
            return 32
        case .medium:
            return 44
        case .large:
            return 52
        case .xlarge:
            return 60
        }
    }
}

// MARK: - Icon Position

enum IconPosition {
    case leading
    case trailing
}

// MARK: - Convenience Initializers

extension PrimaryButton {
    /// 创建主要按钮
    static func primary(
        _ title: String,
        size: ButtonSize = .medium,
        isEnabled: Bool = true,
        isLoading: Bool = false,
        icon: String? = nil,
        action: @escaping () -> Void
    ) -> PrimaryButton {
        PrimaryButton(
            title,
            style: .primary,
            size: size,
            isEnabled: isEnabled,
            isLoading: isLoading,
            icon: icon,
            action: action
        )
    }
    
    /// 创建次要按钮
    static func secondary(
        _ title: String,
        size: ButtonSize = .medium,
        isEnabled: Bool = true,
        icon: String? = nil,
        action: @escaping () -> Void
    ) -> PrimaryButton {
        PrimaryButton(
            title,
            style: .secondary,
            size: size,
            isEnabled: isEnabled,
            icon: icon,
            action: action
        )
    }
    
    /// 创建轮廓按钮
    static func outline(
        _ title: String,
        size: ButtonSize = .medium,
        isEnabled: Bool = true,
        icon: String? = nil,
        action: @escaping () -> Void
    ) -> PrimaryButton {
        PrimaryButton(
            title,
            style: .outline,
            size: size,
            isEnabled: isEnabled,
            icon: icon,
            action: action
        )
    }
    
    /// 创建幽灵按钮
    static func ghost(
        _ title: String,
        size: ButtonSize = .medium,
        isEnabled: Bool = true,
        icon: String? = nil,
        action: @escaping () -> Void
    ) -> PrimaryButton {
        PrimaryButton(
            title,
            style: .ghost,
            size: size,
            isEnabled: isEnabled,
            icon: icon,
            action: action
        )
    }
    
    /// 创建危险按钮
    static func destructive(
        _ title: String,
        size: ButtonSize = .medium,
        isEnabled: Bool = true,
        icon: String? = nil,
        action: @escaping () -> Void
    ) -> PrimaryButton {
        PrimaryButton(
            title,
            style: .destructive,
            size: size,
            isEnabled: isEnabled,
            icon: icon,
            action: action
        )
    }
}

// MARK: - Preview

struct PrimaryButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: AppSpacing.lg) {
            // 不同样式的按钮
            PrimaryButton.primary("主要按钮", icon: "star.fill") {}
            PrimaryButton.secondary("次要按钮", icon: "heart") {}
            PrimaryButton.outline("轮廓按钮", icon: "plus") {}
            PrimaryButton.ghost("幽灵按钮", icon: "arrow.right") {}
            PrimaryButton.destructive("危险按钮", icon: "trash") {}
            
            // 不同尺寸的按钮
            HStack(spacing: AppSpacing.md) {
                PrimaryButton.primary("小", size: .small) {}
                PrimaryButton.primary("中", size: .medium) {}
                PrimaryButton.primary("大", size: .large) {}
            }
            
            // 状态按钮
            HStack(spacing: AppSpacing.md) {
                PrimaryButton.primary("禁用", isEnabled: false) {}
                PrimaryButton.primary("加载中", isLoading: true) {}
            }
        }
        .padding(AppSpacing.large)
        .background(AppColors.background)
    }
}