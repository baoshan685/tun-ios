//
//  QuickActionCard.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import SwiftUI
import Foundation

/// 快速操作卡片组件
/// 用于显示主要功能的快速入口
struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let gradient: [Color]
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var animateIcon = false
    
    var body: some View {
        Button(action: {
            // 触觉反馈
            let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
            impactFeedback.impactOccurred()
            
            // 执行动作
            action()
        }) {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                // 顶部图标
                HStack {
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 48, height: 48)
                        
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.white)
                            .scaleEffect(animateIcon ? 1.1 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: animateIcon)
                    }
                }
                
                // 文本内容
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(title)
                        .font(AppFonts.headline())
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(AppFonts.caption1())
                        .foregroundColor(.white.opacity(0.8))
                        .lineLimit(2)
                }
                
                Spacer(minLength: 0)
            }
            .padding(AppSpacing.lg)
            .frame(width: 160, height: 120)
            .background(
                LinearGradient(
                    colors: gradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(AppCornerRadius.large)
            .shadow(
                color: color.opacity(0.3),
                radius: 8,
                x: 0,
                y: 4
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0) { pressing in
            withAnimation {
                isPressed = pressing
                if pressing {
                    animateIcon = true
                }
            }
        } perform: {
            // 长按操作
        }
        .onAppear {
            // 入场动画
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.1...0.5)) {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                    animateIcon = true
                }
            }
        }
    }
}

/// 大尺寸快速操作卡片
struct LargeQuickActionCard: View {
    let title: String
    let subtitle: String
    let description: String
    let icon: String
    let color: Color
    let gradient: [Color]
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.lg) {
                // 左侧图标
                ZStack {
                    RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                // 右侧内容
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(title)
                        .font(AppFonts.title3())
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    Text(subtitle)
                        .font(AppFonts.subheadline())
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(1)
                    
                    Text(description)
                        .font(AppFonts.caption1())
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(2)
                }
                
                Spacer()
                
                // 箭头
                Image(systemName: "arrow.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(AppSpacing.lg)
            .background(
                LinearGradient(
                    colors: gradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(AppCornerRadius.large)
            .shadow(
                color: color.opacity(0.3),
                radius: 12,
                x: 0,
                y: 6
            )
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0) { pressing in
            withAnimation {
                isPressed = pressing
            }
        } perform: {}
    }
}

/// 紧凑型快速操作卡片
struct CompactQuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: AppSpacing.sm) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color, color.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                }
                
                Text(title)
                    .font(AppFonts.caption1(.medium))
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                    .fill(AppColors.surface)
                    .shadow(
                        color: AppColors.shadow.opacity(0.1),
                        radius: 4,
                        x: 0,
                        y: 2
                    )
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.8), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0) { pressing in
            withAnimation {
                isPressed = pressing
            }
        } perform: {}
    }
}

/// 活动项组件
struct ActivityItem: View {
    let activity: ActivityData
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // 左侧图标
            ZStack {
                Circle()
                    .fill(activityColor.opacity(0.1))
                    .frame(width: 36, height: 36)
                
                Image(systemName: activityIcon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(activityColor)
            }
            
            // 中间内容
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(activity.title)
                    .font(AppFonts.subheadline())
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)
                
                Text(activity.description)
                    .font(AppFonts.caption1())
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // 右侧时间
            Text(timeAgoText)
                .font(AppFonts.caption2())
                .foregroundColor(AppColors.textTertiary)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppCornerRadius.small)
                .fill(AppColors.surface)
        )
    }
    
    private var activityIcon: String {
        switch activity.type {
        case .itemAdded:
            return "plus.circle.fill"
        case .itemRemoved:
            return "minus.circle.fill"
        case .stockUpdated:
            return "arrow.up.arrow.down.circle.fill"
        case .orderImported:
            return "doc.append.fill"
        case .aiRecognition:
            return "camera.viewfinder"
        }
    }
    
    private var activityColor: Color {
        switch activity.type {
        case .itemAdded:
            return AppColors.success
        case .itemRemoved:
            return AppColors.error
        case .stockUpdated:
            return AppColors.info
        case .orderImported:
            return AppColors.primary
        case .aiRecognition:
            return AppColors.secondary
        }
    }
    
    private var timeAgoText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: activity.timestamp, relativeTo: Date())
    }
}

/// 快速操作网格
struct QuickActionGrid: View {
    let actions: [QuickAction]
    let columns: Int
    
    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.md), count: columns),
            spacing: AppSpacing.md
        ) {
            ForEach(actions, id: \.id) { action in
                if action.isLarge {
                    LargeQuickActionCard(
                        title: action.title,
                        subtitle: action.subtitle ?? "",
                        description: action.description ?? "",
                        icon: action.icon,
                        color: action.color,
                        gradient: action.gradient,
                        action: action.action
                    )
                } else if action.isCompact {
                    CompactQuickActionCard(
                        title: action.title,
                        icon: action.icon,
                        color: action.color,
                        action: action.action
                    )
                } else {
                    QuickActionCard(
                        title: action.title,
                        subtitle: action.subtitle ?? "",
                        icon: action.icon,
                        color: action.color,
                        gradient: action.gradient,
                        action: action.action
                    )
                }
            }
        }
    }
}

// MARK: - Supporting Models

struct QuickAction {
    let id = UUID()
    let title: String
    let subtitle: String?
    let description: String?
    let icon: String
    let color: Color
    let gradient: [Color]
    let isLarge: Bool
    let isCompact: Bool
    let action: () -> Void
    
    init(
        title: String,
        subtitle: String? = nil,
        description: String? = nil,
        icon: String,
        color: Color,
        gradient: [Color]? = nil,
        isLarge: Bool = false,
        isCompact: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.description = description
        self.icon = icon
        self.color = color
        self.gradient = gradient ?? [color, color.opacity(0.8)]
        self.isLarge = isLarge
        self.isCompact = isCompact
        self.action = action
    }
}

// MARK: - Preview

struct QuickActionCard_Previews: PreviewProvider {
    static let sampleActions = [
        QuickAction(
            title: "AI识别",
            subtitle: "拍照识别物品",
            icon: "camera.viewfinder",
            color: AppColors.secondary,
            action: { print("AI识别") }
        ),
        QuickAction(
            title: "添加物品",
            subtitle: "手动录入",
            icon: "plus.circle.fill",
            color: AppColors.success,
            action: { print("添加物品") }
        ),
        QuickAction(
            title: "导入订单",
            subtitle: "批量导入",
            icon: "doc.append.fill",
            color: AppColors.info,
            action: { print("导入订单") }
        ),
        QuickAction(
            title: "扫码查找",
            subtitle: "快速定位",
            icon: "qrcode.viewfinder",
            color: AppColors.primary,
            action: { print("扫码查找") }
        )
    ]
    
    static let sampleActivity = ActivityData(
        id: "1",
        type: .itemAdded,
        title: "添加了新物品",
        description: "iPhone 15 Pro Max 256GB",
        timestamp: Date().addingTimeInterval(-3600)
    )
    
    static var previews: some View {
        ScrollView {
            VStack(spacing: AppSpacing.xl) {
                // 标准快速操作卡片
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppSpacing.md) {
                        ForEach(sampleActions, id: \.id) { action in
                            QuickActionCard(
                                title: action.title,
                                subtitle: action.subtitle ?? "",
                                icon: action.icon,
                                color: action.color,
                                gradient: action.gradient,
                                action: action.action
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.lg)
                }
                
                // 大尺寸卡片
                LargeQuickActionCard(
                    title: "AI智能识别",
                    subtitle: "拍照自动识别物品信息",
                    description: "使用先进的AI技术，快速识别物品并自动填充信息",
                    icon: "camera.viewfinder",
                    color: AppColors.secondary,
                    gradient: [AppColors.secondary, AppColors.secondary.opacity(0.7)]
                ) {
                    print("大尺寸AI识别")
                }
                .padding(.horizontal, AppSpacing.lg)
                
                // 紧凑型卡片网格
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: AppSpacing.md), count: 4),
                    spacing: AppSpacing.md
                ) {
                    ForEach(sampleActions, id: \.id) { action in
                        CompactQuickActionCard(
                            title: action.title,
                            icon: action.icon,
                            color: action.color,
                            action: action.action
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                
                // 活动项
                VStack(spacing: AppSpacing.sm) {
                    ActivityItem(activity: sampleActivity)
                    ActivityItem(activity: ActivityData(
                        id: "2",
                        type: .stockUpdated,
                        title: "更新了库存",
                        description: "MacBook Pro 库存 +5",
                        timestamp: Date().addingTimeInterval(-7200)
                    ))
                }
                .padding(.horizontal, AppSpacing.lg)
            }
        }
        .background(AppColors.background)
    }
}