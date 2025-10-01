//
//  CardView.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import SwiftUI

/// 现代化卡片组件
/// 基于HTML高保真页面设计的卡片样式
struct CardView<Content: View>: View {
    let content: Content
    let backgroundColor: Color
    let cornerRadius: CGFloat
    let shadowStyle: ShadowStyle
    let padding: EdgeInsets
    let borderColor: Color?
    let borderWidth: CGFloat
    
    init(
        backgroundColor: Color = AppColors.cardBackground,
        cornerRadius: CGFloat = AppCornerRadius.card,
        shadowStyle: ShadowStyle = AppShadows.card,
        padding: EdgeInsets = .card,
        borderColor: Color? = nil,
        borderWidth: CGFloat = 0,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.backgroundColor = backgroundColor
        self.cornerRadius = cornerRadius
        self.shadowStyle = shadowStyle
        self.padding = padding
        self.borderColor = borderColor
        self.borderWidth = borderWidth
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(
                                borderColor ?? Color.clear,
                                lineWidth: borderWidth
                            )
                    )
            )
            .applyShadow(shadowStyle)
    }
}

// MARK: - CardView Variants

// MARK: - CardView Factory Methods

struct CardViewFactory {
    /// 创建标准卡片
    static func standard<T: View>(
        @ViewBuilder content: @escaping () -> T
    ) -> some View {
        CardView(
            backgroundColor: AppColors.cardBackground,
            cornerRadius: AppCornerRadius.card,
            shadowStyle: AppShadows.card,
            padding: .card,
            content: content
        )
    }
    
    /// 创建小卡片
    static func small<T: View>(
        @ViewBuilder content: @escaping () -> T
    ) -> some View {
        CardView(
            backgroundColor: AppColors.cardBackground,
            cornerRadius: AppCornerRadius.small,
            shadowStyle: AppShadows.small,
            padding: EdgeInsets(
                top: AppSpacing.cardPadding,
                leading: AppSpacing.cardPadding,
                bottom: AppSpacing.cardPadding,
                trailing: AppSpacing.cardPadding
            ),
            content: content
        )
    }
    
    /// 创建突出显示卡片
    static func highlighted<T: View>(
        @ViewBuilder content: @escaping () -> T
    ) -> some View {
        CardView(
            backgroundColor: AppColors.cardBackground,
            cornerRadius: AppCornerRadius.card,
            shadowStyle: AppShadows.cardHover,
            padding: .card,
            borderColor: AppColors.primary,
            borderWidth: 1,
            content: content
        )
    }
    
    /// 创建透明卡片
    static func transparent<T: View>(
        @ViewBuilder content: @escaping () -> T
    ) -> some View {
        CardView(
            backgroundColor: AppColors.cardBackground.opacity(0.8),
            cornerRadius: AppCornerRadius.card,
            shadowStyle: AppShadows.light,
            padding: .card,
            content: content
        )
    }
    
    /// 创建无阴影卡片
    static func flat<T: View>(
        @ViewBuilder content: @escaping () -> T
    ) -> some View {
        CardView(
            backgroundColor: AppColors.cardBackground,
            cornerRadius: AppCornerRadius.card,
            shadowStyle: AppShadows.none,
            padding: .card,
            borderColor: AppColors.border,
            borderWidth: 1,
            content: content
        )
    }
}

// MARK: - Interactive Card View

/// 可交互的卡片组件
struct InteractiveCardView<Content: View>: View {
    let content: Content
    let action: () -> Void
    let backgroundColor: Color
    let cornerRadius: CGFloat
    let padding: EdgeInsets
    
    @State private var isPressed = false
    
    init(
        backgroundColor: Color = AppColors.cardBackground,
        cornerRadius: CGFloat = AppCornerRadius.card,
        padding: EdgeInsets = .card,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.action = action
        self.backgroundColor = backgroundColor
        self.cornerRadius = cornerRadius
        self.padding = padding
    }
    
    var body: some View {
        Button(action: action) {
            content
                .padding(padding)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(backgroundColor)
                )
                .scaleEffect(isPressed ? 0.98 : 1.0)
                .applyShadow(isPressed ? AppShadows.buttonPressed : AppShadows.card)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

// MARK: - Preview

struct CardView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: AppSpacing.lg) {
            // 标准卡片
            CardView(
                backgroundColor: AppColors.cardBackground,
                cornerRadius: AppCornerRadius.card,
                shadowStyle: AppShadows.card,
                padding: .card
            ) {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("标准卡片")
                        .font(AppFonts.title2())
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text("这是一个标准的卡片组件，具有默认的样式和阴影效果。")
                        .font(AppFonts.body())
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            
            // 小卡片
            CardView(
                backgroundColor: AppColors.cardBackground,
                cornerRadius: AppCornerRadius.small,
                shadowStyle: AppShadows.small,
                padding: EdgeInsets(
                    top: AppSpacing.cardPadding,
                    leading: AppSpacing.cardPadding,
                    bottom: AppSpacing.cardPadding,
                    trailing: AppSpacing.cardPadding
                )
            ) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(AppColors.primary)
                    Text("小卡片")
                        .font(AppFonts.callout())
                        .foregroundColor(AppColors.textPrimary)
                }
            }
            
            // 突出显示卡片
            CardView(
                backgroundColor: AppColors.cardBackground,
                cornerRadius: AppCornerRadius.card,
                shadowStyle: AppShadows.cardHover,
                padding: .card,
                borderColor: AppColors.primary,
                borderWidth: 1
            ) {
                VStack(spacing: AppSpacing.sm) {
                    Text("突出显示卡片")
                        .font(AppFonts.title2())
                        .foregroundColor(AppColors.textPrimary)
                    
                    Text("具有边框和增强阴影的卡片")
                        .font(AppFonts.body())
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            
            // 可交互卡片
            InteractiveCardView(action: {}) {
                HStack {
                    Image(systemName: "hand.tap")
                        .foregroundColor(AppColors.primary)
                    Text("可交互卡片")
                        .font(AppFonts.callout())
                        .foregroundColor(AppColors.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(AppColors.textTertiary)
                }
            }
        }
        .padding(AppSpacing.screenPadding)
        .background(AppColors.background)
    }
}