//
//  EmptyStateView.swift
//  tun-ios
//
//  Created by SOLO Coding on 2025-01-24.
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let actionTitle: String?
    let action: (() -> Void)?
    
    init(
        icon: String,
        title: String,
        subtitle: String,
        color: Color = AppColors.textSecondary,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.actionTitle = actionTitle
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            // 动画图标
            ZStack {
                Circle()
                    .fill(AppColors.surfaceSecondary)
                    .frame(width: 120, height: 120)
                    .shadow(
                        color: AppColors.shadow.opacity(0.1),
                        radius: 8,
                        x: 0,
                        y: 4
                    )
                
                Image(systemName: icon)
                    .font(.system(size: 50, weight: .light))
                    .foregroundColor(color)
            }
            
            VStack(spacing: AppSpacing.md) {
                Text(title)
                    .font(AppFonts.title2())
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(AppFonts.subheadline())
                    .foregroundColor(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
            
            // 操作按钮
            if let actionTitle = actionTitle, let action = action {
                Button(action: {
                    HapticFeedback.medium()
                    action()
                }) {
                    HStack(spacing: AppSpacing.sm) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                        Text(actionTitle)
                            .font(AppFonts.body().weight(.medium))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.vertical, AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppCornerRadius.large)
                            .fill(AppColors.primary)
                            .shadow(
                                color: AppColors.primary.opacity(0.3),
                                radius: 8,
                                x: 0,
                                y: 4
                            )
                    )
                }
                .buttonStyle(.primary)
                .microInteraction(.bounce, trigger: false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(AppSpacing.xl)
    }
}

// MARK: - Preview

struct EmptyStateView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            EmptyStateView(
                icon: "clock.fill",
                title: "暂无活动",
                subtitle: "开始使用应用来查看活动记录",
                color: AppColors.textTertiary
            )
            .previewDisplayName("无操作按钮")
            
            EmptyStateView(
                icon: "tray",
                title: "暂无数据",
                subtitle: "您还没有添加任何物品",
                actionTitle: "添加物品"
            ) {
                // 操作
            }
            .previewDisplayName("有操作按钮")
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}