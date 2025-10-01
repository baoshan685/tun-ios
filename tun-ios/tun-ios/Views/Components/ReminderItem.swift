import SwiftUI

/// 提醒项组件
struct ReminderItem: View {
    let reminder: ReminderData
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            // 优先级指示器
            RoundedRectangle(cornerRadius: 2)
                .fill(priorityColor)
                .frame(width: 4, height: 40)
            
            // 图标
            Image(systemName: typeIcon)
                .font(AppFonts.title3())
                .fontWeight(.medium)
                .foregroundColor(priorityColor)
                .frame(width: 24, height: 24)
            
            // 内容
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(reminder.title)
                    .font(AppFonts.subheadline())
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)
                
                Text(reminder.message)
                    .font(AppFonts.caption1())
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(2)
                
                Text(timeAgoText)
                    .font(AppFonts.caption2())
                    .foregroundColor(AppColors.textTertiary)
            }
            
            Spacer()
            
            // 操作按钮
            Button(action: action) {
                Image(systemName: "chevron.right")
                    .font(AppFonts.caption1())
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.textTertiary)
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                .fill(AppColors.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                        .stroke(priorityColor.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private var priorityColor: Color {
        switch reminder.priority {
        case .urgent:
            return AppColors.error
        case .high:
            return AppColors.warning
        case .medium:
            return AppColors.info
        case .low:
            return AppColors.textTertiary
        }
    }
    
    private var typeIcon: String {
        switch reminder.type {
        case .lowStock:
            return "exclamationmark.triangle.fill"
        case .expiringSoon:
            return "clock.fill"
        case .maintenanceRequired:
            return "wrench.fill"
        case .orderPending:
            return "doc.text.fill"
        }
    }
    
    private var timeAgoText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: reminder.createdAt, relativeTo: Date())
    }
}

#Preview {
    VStack(spacing: AppSpacing.md) {
        ReminderItem(
            reminder: ReminderData(
                id: "1",
                type: .lowStock,
                title: "库存不足",
                message: "iPhone 15 Pro 库存仅剩 2 件，建议及时补货",
                priority: .high,
                createdAt: Date().addingTimeInterval(-3600)
            )
        ) {
            print("Reminder tapped")
        }
        
        ReminderItem(
            reminder: ReminderData(
                id: "2",
                type: .expiringSoon,
                title: "即将过期",
                message: "牛奶将在 2 天后过期，请及时使用",
                priority: .medium,
                createdAt: Date().addingTimeInterval(-1800)
            )
        ) {
            print("Reminder tapped")
        }
        
        ReminderItem(
            reminder: ReminderData(
                id: "3",
                type: .maintenanceRequired,
                title: "维护提醒",
                message: "设备需要定期维护检查",
                priority: .low,
                createdAt: Date().addingTimeInterval(-7200)
            )
        ) {
            print("Reminder tapped")
        }
    }
    .padding()
    .background(AppColors.background)
}