//
//  GlassEffect.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import SwiftUI

/// 毛玻璃效果组件
/// 基于现代设计的毛玻璃背景效果
struct GlassEffect: View {
    let style: GlassStyle
    let cornerRadius: CGFloat
    let borderColor: Color?
    let borderWidth: CGFloat
    
    init(
        style: GlassStyle = .regular,
        cornerRadius: CGFloat = AppCornerRadius.card,
        borderColor: Color? = nil,
        borderWidth: CGFloat = 0
    ) {
        self.style = style
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.borderWidth = borderWidth
    }
    
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(style.backgroundColor)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .opacity(style.materialOpacity)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        borderColor ?? style.defaultBorderColor,
                        lineWidth: borderWidth > 0 ? borderWidth : style.defaultBorderWidth
                    )
            )
    }
}

// MARK: - Glass Styles

enum GlassStyle {
    case light
    case regular
    case dark
    case ultraLight
    case prominent
    
    var backgroundColor: Color {
        switch self {
        case .light:
            return Color.white.opacity(0.1)
        case .regular:
            return Color.white.opacity(0.05)
        case .dark:
            return Color.black.opacity(0.1)
        case .ultraLight:
            return Color.white.opacity(0.15)
        case .prominent:
            return Color.white.opacity(0.08)
        }
    }
    
    var materialOpacity: Double {
        switch self {
        case .light:
            return 0.8
        case .regular:
            return 0.6
        case .dark:
            return 0.4
        case .ultraLight:
            return 0.9
        case .prominent:
            return 0.7
        }
    }
    
    var defaultBorderColor: Color {
        switch self {
        case .light, .ultraLight:
            return Color.white.opacity(0.2)
        case .regular, .prominent:
            return Color.white.opacity(0.1)
        case .dark:
            return Color.black.opacity(0.2)
        }
    }
    
    var defaultBorderWidth: CGFloat {
        return 0.5
    }
}

// MARK: - Glass Container

/// 毛玻璃容器组件
struct GlassContainer<Content: View>: View {
    let content: Content
    let style: GlassStyle
    let cornerRadius: CGFloat
    let padding: EdgeInsets
    let shadowStyle: ShadowStyle
    
    init(
        style: GlassStyle = .regular,
        cornerRadius: CGFloat = AppCornerRadius.card,
        padding: EdgeInsets = .card,
        shadowStyle: ShadowStyle = AppShadows.medium,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.style = style
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.shadowStyle = shadowStyle
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                GlassEffect(
                    style: style,
                    cornerRadius: cornerRadius
                )
            )
            .applyShadow(shadowStyle)
    }
}

// MARK: - Glass Button

/// 毛玻璃按钮组件
struct GlassButton: View {
    let title: String
    let action: () -> Void
    let style: GlassStyle
    let size: ButtonSize
    let icon: String?
    let isEnabled: Bool
    
    @State private var isPressed = false
    
    init(
        _ title: String,
        style: GlassStyle = .regular,
        size: ButtonSize = .medium,
        icon: String? = nil,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.action = action
        self.style = style
        self.size = size
        self.icon = icon
        self.isEnabled = isEnabled
    }
    
    var body: some View {
        Button(action: isEnabled ? action : {}) {
            HStack(spacing: AppSpacing.small) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(size.iconFont)
                }
                
                Text(title)
                    .font(size.font)
                    .fontWeight(.medium)
            }
            .foregroundColor(textColor)
            .padding(size.padding)
            .background(
                GlassEffect(
                    style: style,
                    cornerRadius: size.cornerRadius,
                    borderColor: style.defaultBorderColor,
                    borderWidth: 1
                )
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .opacity(isEnabled ? 1.0 : 0.6)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!isEnabled)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
    
    private var textColor: Color {
        switch style {
        case .light, .ultraLight, .regular, .prominent:
            return AppColors.textPrimary
        case .dark:
            return .white
        }
    }
}

// MARK: - Glass Card

/// 毛玻璃卡片组件
struct GlassCard<Content: View>: View {
    let content: Content
    let style: GlassStyle
    let cornerRadius: CGFloat
    let padding: EdgeInsets
    
    init(
        style: GlassStyle = .regular,
        cornerRadius: CGFloat = AppCornerRadius.card,
        padding: EdgeInsets = .card,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.style = style
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                GlassEffect(
                    style: style,
                    cornerRadius: cornerRadius,
                    borderColor: style.defaultBorderColor,
                    borderWidth: 1
                )
            )
            .applyShadow(AppShadows.medium)
    }
}

// MARK: - Glass Navigation Bar

/// 毛玻璃导航栏背景
struct GlassNavigationBackground: View {
    let style: GlassStyle
    
    init(style: GlassStyle = .ultraLight) {
        self.style = style
    }
    
    var body: some View {
        Rectangle()
            .fill(.ultraThinMaterial)
            .overlay(
                Rectangle()
                    .fill(style.backgroundColor)
            )
            .overlay(
                Rectangle()
                    .fill(Color.clear)
                    .background(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    ),
                alignment: .top
            )
    }
}

// MARK: - View Extensions

extension View {
    /// 应用毛玻璃背景
    func glassBackground(
        style: GlassStyle = .regular,
        cornerRadius: CGFloat = AppCornerRadius.card
    ) -> some View {
        self.background(
            GlassEffect(
                style: style,
                cornerRadius: cornerRadius
            )
        )
    }
    
    /// 应用毛玻璃容器
    func glassContainer(
        style: GlassStyle = .regular,
        cornerRadius: CGFloat = AppCornerRadius.card,
        padding: EdgeInsets = .card
    ) -> some View {
        GlassContainer(
            style: style,
            cornerRadius: cornerRadius,
            padding: padding
        ) {
            self
        }
    }
}

// MARK: - Preview

struct GlassEffect_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                colors: [
                    AppColors.primary.opacity(0.3),
                    AppColors.secondary.opacity(0.3),
                    AppColors.accent.opacity(0.3)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: AppSpacing.lg) {
                // 不同样式的毛玻璃卡片
                GlassCard(style: .light) {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        Text("轻量毛玻璃")
                            .font(AppFonts.headline())
                            .foregroundColor(AppColors.textPrimary)
                        Text("Light glass effect")
                            .font(AppFonts.body())
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                GlassCard(style: .regular) {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        Text("标准毛玻璃")
                            .font(AppFonts.headline())
                            .foregroundColor(AppColors.textPrimary)
                        Text("Regular glass effect")
                            .font(AppFonts.body())
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                GlassCard(style: .prominent) {
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        Text("突出毛玻璃")
                            .font(AppFonts.headline())
                            .foregroundColor(AppColors.textPrimary)
                        Text("Prominent glass effect")
                            .font(AppFonts.body())
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                
                // 毛玻璃按钮
                HStack(spacing: AppSpacing.md) {
                    GlassButton("取消", style: .light, icon: "xmark") {}
                    GlassButton("确认", style: .prominent, icon: "checkmark") {}
                }
            }
            .padding(AppSpacing.large)
        }
    }
}