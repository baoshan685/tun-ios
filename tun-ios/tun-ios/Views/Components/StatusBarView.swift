//
//  StatusBarView.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import SwiftUI

/// 状态栏组件
/// 用于显示各种状态信息的现代化组件
struct StatusBarView: View {
    let status: StatusType
    let message: String
    let showIcon: Bool
    let showCloseButton: Bool
    let onClose: (() -> Void)?
    
    init(
        status: StatusType,
        message: String,
        showIcon: Bool = true,
        showCloseButton: Bool = false,
        onClose: (() -> Void)? = nil
    ) {
        self.status = status
        self.message = message
        self.showIcon = showIcon
        self.showCloseButton = showCloseButton
        self.onClose = onClose
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            // 状态图标
            if showIcon {
                Image(systemName: status.iconName)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(status.iconColor)
            }
            
            // 状态消息
            Text(message)
                .font(AppFonts.body())
                .foregroundColor(status.textColor)
                .multilineTextAlignment(.leading)
            
            Spacer()
            
            // 关闭按钮
            if showCloseButton {
                Button(action: onClose ?? {}) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(status.textColor.opacity(0.7))
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppCornerRadius.small)
                .fill(status.backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: AppCornerRadius.small)
                        .stroke(status.borderColor, lineWidth: 1)
                )
        )
    }
}

// MARK: - Status Types

enum StatusType {
    case info
    case success
    case warning
    case error
    case loading
    case offline
    case syncing
    case updated
    
    var backgroundColor: Color {
        switch self {
        case .info:
            return AppColors.info.opacity(0.1)
        case .success:
            return AppColors.success.opacity(0.1)
        case .warning:
            return AppColors.warning.opacity(0.1)
        case .error:
            return AppColors.error.opacity(0.1)
        case .loading:
            return AppColors.surfaceSecondary
        case .offline:
            return AppColors.textTertiary.opacity(0.1)
        case .syncing:
            return AppColors.primary.opacity(0.1)
        case .updated:
            return AppColors.success.opacity(0.1)
        }
    }
    
    var textColor: Color {
        switch self {
        case .info:
            return AppColors.info
        case .success, .updated:
            return AppColors.success
        case .warning:
            return AppColors.warning
        case .error:
            return AppColors.error
        case .loading:
            return AppColors.textSecondary
        case .offline:
            return AppColors.textTertiary
        case .syncing:
            return AppColors.primary
        }
    }
    
    var iconColor: Color {
        return textColor
    }
    
    var borderColor: Color {
        switch self {
        case .info:
            return AppColors.info.opacity(0.3)
        case .success, .updated:
            return AppColors.success.opacity(0.3)
        case .warning:
            return AppColors.warning.opacity(0.3)
        case .error:
            return AppColors.error.opacity(0.3)
        case .loading:
            return AppColors.border
        case .offline:
            return AppColors.textTertiary.opacity(0.3)
        case .syncing:
            return AppColors.primary.opacity(0.3)
        }
    }
    
    var iconName: String {
        switch self {
        case .info:
            return "info.circle.fill"
        case .success:
            return "checkmark.circle.fill"
        case .warning:
            return "exclamationmark.triangle.fill"
        case .error:
            return "xmark.circle.fill"
        case .loading:
            return "clock.fill"
        case .offline:
            return "wifi.slash"
        case .syncing:
            return "arrow.triangle.2.circlepath"
        case .updated:
            return "checkmark.circle.fill"
        }
    }
}

// MARK: - Status Badge

/// 状态徽章组件
struct StatusIndicatorBadge: View {
    let status: StatusType
    let text: String?
    let size: BadgeSize
    
    init(
        status: StatusType,
        text: String? = nil,
        size: BadgeSize = .medium
    ) {
        self.status = status
        self.text = text
        self.size = size
    }
    
    var body: some View {
        HStack(spacing: size.spacing) {
            // 状态指示器
            Circle()
                .fill(status.iconColor)
                .frame(width: size.indicatorSize, height: size.indicatorSize)
            
            // 状态文本
            if let text = text {
                Text(text)
                    .font(size.font)
                    .foregroundColor(status.textColor)
            }
        }
        .padding(.horizontal, size.horizontalPadding)
        .padding(.vertical, size.verticalPadding)
        .background(
            Capsule()
                .fill(status.backgroundColor)
                .overlay(
                    Capsule()
                        .stroke(status.borderColor, lineWidth: 1)
                )
        )
    }
}

// MARK: - Badge Sizes

enum BadgeSize {
    case small
    case medium
    case large
    
    var indicatorSize: CGFloat {
        switch self {
        case .small:
            return 6
        case .medium:
            return 8
        case .large:
            return 10
        }
    }
    
    var font: Font {
        switch self {
        case .small:
            return AppFonts.caption2()
        case .medium:
            return AppFonts.caption1()
        case .large:
            return AppFonts.footnote()
        }
    }
    
    var spacing: CGFloat {
        switch self {
        case .small:
            return 4
        case .medium:
            return 6
        case .large:
            return 8
        }
    }
    
    var horizontalPadding: CGFloat {
        switch self {
        case .small:
            return 6
        case .medium:
            return 8
        case .large:
            return 12
        }
    }
    
    var verticalPadding: CGFloat {
        switch self {
        case .small:
            return 2
        case .medium:
            return 4
        case .large:
            return 6
        }
    }
}

// MARK: - Connection Status

/// 连接状态组件
struct ConnectionStatusView: View {
    let isConnected: Bool
    let lastSyncTime: Date?
    
    init(isConnected: Bool, lastSyncTime: Date? = nil) {
        self.isConnected = isConnected
        self.lastSyncTime = lastSyncTime
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            // 连接状态指示器
            Circle()
                .fill(isConnected ? AppColors.success : AppColors.error)
                .frame(width: 8, height: 8)
            
            // 状态文本
            Text(statusText)
                .font(AppFonts.caption1())
                .foregroundColor(AppColors.textSecondary)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(
            Capsule()
                .fill(AppColors.surfaceSecondary)
        )
    }
    
    private var statusText: String {
        if isConnected {
            if let lastSyncTime = lastSyncTime {
                let formatter = RelativeDateTimeFormatter()
                formatter.unitsStyle = .abbreviated
                return "已同步 \(formatter.localizedString(for: lastSyncTime, relativeTo: Date()))"
            } else {
                return "已连接"
            }
        } else {
            return "离线"
        }
    }
}

// MARK: - Progress Status

/// 进度状态组件
struct ProgressStatusView: View {
    let progress: Double
    let message: String
    let showPercentage: Bool
    
    init(
        progress: Double,
        message: String,
        showPercentage: Bool = true
    ) {
        self.progress = progress
        self.message = message
        self.showPercentage = showPercentage
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack {
                Text(message)
                    .font(AppFonts.caption1())
                    .foregroundColor(AppColors.textSecondary)
                
                Spacer()
                
                if showPercentage {
                    Text("\(Int(progress * 100))%")
                        .font(AppFonts.caption1())
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: AppColors.primary))
                .scaleEffect(y: 0.5)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs)
        .background(
            RoundedRectangle(cornerRadius: AppCornerRadius.small)
                .fill(AppColors.surfaceSecondary)
        )
    }
}

// MARK: - Preview

struct StatusBarView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: AppSpacing.md) {
            // 不同类型的状态栏
            StatusBarView(
                status: .success,
                message: "数据同步成功",
                showCloseButton: true
            ) {}
            
            StatusBarView(
                status: .warning,
                message: "网络连接不稳定，请检查网络设置"
            )
            
            StatusBarView(
                status: .error,
                message: "同步失败，请重试",
                showCloseButton: true
            ) {}
            
            StatusBarView(
                status: .loading,
                message: "正在同步数据..."
            )
            
            // 状态徽章
            HStack(spacing: AppSpacing.sm) {
                StatusBadge("在线", status: .success, size: .small)
                StatusBadge("同步中", status: .warning, size: .medium)
                StatusBadge("离线", status: .error, size: .large)
            }
            
            // 连接状态
            ConnectionStatusView(isConnected: true, lastSyncTime: Date().addingTimeInterval(-300))
            ConnectionStatusView(isConnected: false)
            
            // 进度状态
            ProgressStatusView(
                progress: 0.65,
                message: "正在上传文件"
            )
        }
        .padding(AppSpacing.screenPadding)
        .background(AppColors.background)
    }
}