//
//  ItemCard.swift
//  tun-ios
//
//  Created by SOLO Coding on 2025-01-17.
//

import SwiftUI

/// 物品卡片组件
/// 支持列表和网格两种显示模式
struct ItemCard: View {
    let item: Item
    let style: Style
    let onTap: () -> Void
    let onFavorite: () -> Void
    
    enum Style {
        case list
        case grid
    }
    
    var body: some View {
        switch style {
        case .list:
            listCard
        case .grid:
            gridCard
        }
    }
    
    // MARK: - List Style Card
    private var listCard: some View {
        HStack(spacing: AppSpacing.medium) {
            // 物品图标
            ZStack {
                RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                    .fill(AppColors.surfaceSecondary)
                    .frame(width: 50, height: 50)
                
                if let imageUrl = item.images?.first, !imageUrl.isEmpty {
                    AsyncImage(url: URL(string: imageUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        // 使用新的图标系统
                        Image(systemName: item.iconName)
                            .font(.title2)
                            .foregroundColor(item.iconColor)
                    }
                    .frame(width: 50, height: 50)
                    .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
                } else {
                    // 使用新的图标系统替代emoji
                    Image(systemName: item.iconName)
                        .font(.title2)
                        .foregroundColor(item.iconColor)
                }
            }
            
            // 物品信息
            VStack(alignment: .leading, spacing: 4) {
                // 物品名称
                Text(item.name)
                    .font(AppFonts.headline())
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)
                
                // 存放位置·数量及单位·状态
                Text(locationQuantityStatusText)
                    .font(AppFonts.subheadline())
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // 状态标签
            statusBadge
        }
        .padding(.horizontal, AppSpacing.medium)
        .padding(.vertical, AppSpacing.small)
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
        // NavigationLink will handle tap gestures
        // .onTapGesture removed to prevent conflict with NavigationLink
    }
    
    // MARK: - Grid Style Card
    private var gridCard: some View {
        VStack(spacing: AppSpacing.small) {
            // 物品图标
            ZStack {
                RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                    .fill(AppColors.surfaceSecondary)
                    .frame(height: 80)
                
                if let imageUrl = item.images?.first, !imageUrl.isEmpty {
                    AsyncImage(url: URL(string: imageUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        // 使用新的图标系统
                        Image(systemName: item.iconName)
                            .font(.largeTitle)
                            .foregroundColor(item.iconColor)
                    }
                    .frame(height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
                } else {
                    // 使用新的图标系统替代emoji
                    Image(systemName: item.iconName)
                        .font(.largeTitle)
                        .foregroundColor(item.iconColor)
                }
            }
            
            // 物品信息
            VStack(alignment: .leading, spacing: 2) {
                // 物品名称
                Text(item.name)
                    .font(AppFonts.subheadline())
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // 存放位置·数量及单位·状态
                Text(locationQuantityStatusText)
                    .font(AppFonts.caption1())
                    .foregroundColor(AppColors.textSecondary)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // 状态标签
                HStack {
                    Spacer()
                    statusBadge
                        .scaleEffect(0.8)
                }
            }
        }
        .padding(AppSpacing.small)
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
        // NavigationLink will handle tap gestures
        // .onTapGesture removed to prevent conflict with NavigationLink
    }
    
    // MARK: - Helper Properties
    private var statusColor: Color {
        guard let status = item.status else { return AppColors.success }
        switch status {
        case .normal:
            return AppColors.success
        case .expiring:
            return AppColors.warning
        case .expiringSoon:
            return AppColors.warning
        case .expired:
            return AppColors.error
        case .usedUp:
            return AppColors.textSecondary
        case .lowStock:
            return AppColors.error
        }
    }
    
    private var locationQuantityStatusText: String {
        let location = item.location.isEmpty ? "未设置" : item.location
        let quantity = formatQuantity(item.quantity)
        let unit = item.unit
        let status = item.status?.displayName ?? "正常"
        
        return "\(location)·\(quantity)\(unit)·\(status)"
    }
    
    private var statusBadge: some View {
        Text(item.status?.displayName ?? "正常")
            .font(AppFonts.caption1())
            .fontWeight(.medium)
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: AppCornerRadius.small)
                    .fill(statusColor)
            )
    }
    
    private func formatQuantity(_ quantity: Double) -> String {
        if quantity.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(quantity))
        } else {
            return String(format: "%.1f", quantity)
        }
    }
}

// MARK: - Preview
struct ItemCard_Previews: PreviewProvider {
    static var previews: some View {
        let sampleItem = Item(
            id: 1,
            userId: 1,
            name: "MacBook Pro",
            category: .daily,
            brand: "Apple",
            quantity: 1.0,
            unit: "台",
            price: 12999.0,
            purchaseDate: Date(),
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: nil,
            location: "办公室",
            subLocation: nil,
            notes: "13英寸 M1芯片笔记本电脑",
            images: nil,
            barcode: nil,
            tags: ["工作", "电脑"],
            consumptionRate: nil,
            aiRecognition: nil,
            autoConsumption: nil,
            isRestocked: nil,
            isProcessed: nil,
            status: .normal,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        VStack(spacing: AppSpacing.large) {
            ItemCard(
                item: sampleItem,
                style: .list,
                onTap: {},
                onFavorite: {}
            )
            
            HStack(spacing: AppSpacing.medium) {
                ItemCard(
                    item: sampleItem,
                    style: .grid,
                    onTap: {},
                    onFavorite: {}
                )
                
                ItemCard(
                    item: sampleItem,
                    style: .grid,
                    onTap: {},
                    onFavorite: {}
                )
            }
        }
        .padding()
        .background(AppColors.background)
    }
}