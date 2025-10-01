import SwiftUI

/// 概览卡片组件
struct OverviewCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    let trend: TrendType
    
    enum TrendType {
        case up
        case down
        case stable
        
        var icon: String {
            switch self {
            case .up:
                return "arrow.up.right"
            case .down:
                return "arrow.down.right"
            case .stable:
                return "minus"
            }
        }
        
        var color: Color {
            switch self {
            case .up:
                return AppColors.success
            case .down:
                return AppColors.error
            case .stable:
                return AppColors.textTertiary
            }
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack {
                Image(systemName: icon)
                    .font(AppFonts.title3(.medium))
                    .foregroundColor(color)
                
                Spacer()
                
                Image(systemName: trend.icon)
                    .font(AppFonts.caption1(.medium))
                    .foregroundColor(trend.color)
            }
            
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(value)
                    .font(AppFonts.title2(.bold))
                    .foregroundColor(AppColors.textPrimary)
                
                Text(title)
                    .font(AppFonts.caption1(.medium))
                    .foregroundColor(AppColors.textSecondary)
                
                Text(subtitle)
                    .font(AppFonts.caption2(.regular))
                    .foregroundColor(AppColors.textTertiary)
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppCornerRadius.card)
                .fill(AppColors.cardBackground)
                .shadow(
                    color: AppColors.shadow.opacity(0.1),
                    radius: 4,
                    x: 0,
                    y: 2
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppCornerRadius.card)
                .stroke(color.opacity(0.1), lineWidth: 1)
        )
    }
}

#Preview {
    VStack(spacing: AppSpacing.md) {
        OverviewCard(
            title: "总物品",
            value: "128",
            subtitle: "件商品",
            icon: "cube.box.fill",
            color: AppColors.primary,
            trend: .stable
        )
        
        OverviewCard(
            title: "低库存",
            value: "5",
            subtitle: "需补货",
            icon: "exclamationmark.triangle.fill",
            color: AppColors.warning,
            trend: .down
        )
        
        OverviewCard(
            title: "本月新增",
            value: "12",
            subtitle: "新商品",
            icon: "plus.circle.fill",
            color: AppColors.success,
            trend: .up
        )
    }
    .padding()
    .background(AppColors.background)
}