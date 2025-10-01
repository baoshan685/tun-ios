//
//  ItemDetailView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI

struct ItemDetailView: View {
    let item: Item
    @EnvironmentObject var itemViewModel: ItemViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingEditView = false
    @State private var showingDeleteAlert = false
    @State private var showingImageViewer = false
    @State private var showingConsumptionSheet = false
    @State private var consumptionQuantity = 1
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(red: 0.97, green: 0.98, blue: 0.99), location: 0.0), // #f8fafc
                        .init(color: Color(red: 0.94, green: 0.96, blue: 1.0).opacity(0.3), location: 1.0) // #eff6ff4d
                    ]),
                    startPoint: UnitPoint(x: 0.0, y: 0.0),
                    endPoint: UnitPoint(x: 1.0, y: 1.0)
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom Navigation Bar
                    customNavigationBar
                    
                    // Content
                    ScrollView {
                        VStack(spacing: 16) {
                            // Main Info Card
                            mainInfoCard
                            
                            // Location Card
                            locationCard
                            
                            // Date Info Card
                            dateInfoCard
                            
                            // Consumption Stats Card
                            consumptionStatsCard
                            
                            // Price Info Card
                            priceInfoCard
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 80)
                    }
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingEditView) {
            EditItemView(item: item)
                .environmentObject(itemViewModel)
        }
        .sheet(isPresented: $showingConsumptionSheet) {
            ConsumptionSheetView(
                item: item,
                quantity: $consumptionQuantity,
                onConsume: { quantity in
                    itemViewModel.consumeItem(item.id, quantity: quantity)
                }
            )
        }
        .alert("删除物品", isPresented: $showingDeleteAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                deleteItem()
            }
        } message: {
            Text("确定要删除 \"\(item.name)\" 吗？此操作无法撤销。")
        }
        .alert("操作失败", isPresented: .constant(itemViewModel.errorMessage != nil)) {
            Button("确定") {
                itemViewModel.clearError()
            }
        } message: {
            if let errorMessage = itemViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .loadingOverlay(isLoading: itemViewModel.isLoading, message: "处理中...")
    }
    
    // MARK: - Custom Navigation Bar
    private var customNavigationBar: some View {
        HStack {
            // Back Button
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    .frame(width: 28, height: 28)
            }
            
            Spacer()
            
            // Title
            Text("物品详情")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
            
            Spacer()
            
            // Action Buttons
            HStack(spacing: 8) {
                // Consume Button
                Button(action: {
                    showingConsumptionSheet = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "minus.circle")
                            .font(.system(size: 16, weight: .medium))
                        Text("消耗")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.08, green: 0.37, blue: 0.99)) // #155dfc
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(red: 0.94, green: 0.96, blue: 1.0)) // #eff6ff
                    .cornerRadius(20)
                }
                
                // Edit Button
                Button(action: {
                    showingEditView = true
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "pencil")
                            .font(.system(size: 16, weight: .medium))
                        Text("编辑")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.19, green: 0.26, blue: 0.35)) // #314158
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color(red: 0.95, green: 0.96, blue: 0.98)) // #f1f5f9
                    .cornerRadius(20)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.white)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 0.89, green: 0.91, blue: 0.94)), // #e2e8f0
            alignment: .bottom
        )
    }
    
    // MARK: - Main Info Card
    private var mainInfoCard: some View {
        VStack(spacing: 16) {
            // Header with name and status
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    // Item Name with Icon
                    HStack(spacing: 12) {
                        // Item Icon
                        ZStack {
                            Circle()
                                .fill(item.iconColor.opacity(0.1))
                                .frame(width: 48, height: 48)
                            
                            Image(systemName: item.iconName)
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(item.iconColor)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name)
                                .font(.system(size: 24, weight: .medium))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                                .lineLimit(2)
                            
                            // Brand and Category
                            HStack(spacing: 4) {
                                if let brand = item.brand, !brand.isEmpty {
                                    Text(brand)
                                        .font(.system(size: 16))
                                        .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                                }
                                 
                                 Text("·")
                                     .font(.system(size: 16))
                                     .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                                 
                                 Text(item.category.displayName)
                                     .font(.system(size: 16))
                                     .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                             }
                         }
                     }
                 }
                 
                 Spacer()
                 
                 // Status Badge
                 statusBadge
             }
             
             // Stock and Value Info
             HStack(spacing: 16) {
                 // Current Stock
                 VStack(spacing: 6) {
                     HStack(spacing: 8) {
                         Image(systemName: "cube.box")
                             .font(.system(size: 16, weight: .medium))
                             .foregroundColor(Color(red: 0.19, green: 0.26, blue: 0.35)) // #314158
                         
                         Text("当前库存")
                             .font(.system(size: 14, weight: .medium))
                             .foregroundColor(Color(red: 0.19, green: 0.26, blue: 0.35)) // #314158
                     }
                     
                     Text("\(Int(item.quantity)) \(item.unit)")
                         .font(.system(size: 20, weight: .medium))
                         .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                 }
                 .frame(maxWidth: .infinity)
                 .padding(.vertical, 12)
                 .padding(.horizontal, 12)
                 .background(Color(red: 0.97, green: 0.98, blue: 0.99)) // #f8fafc
                 .cornerRadius(20)
                 
                 // Total Value
                 VStack(spacing: 6) {
                     HStack(spacing: 8) {
                         Image(systemName: "dollarsign.circle")
                             .font(.system(size: 16, weight: .medium))
                             .foregroundColor(Color(red: 0.19, green: 0.26, blue: 0.35)) // #314158
                         
                         Text("总价值")
                             .font(.system(size: 14, weight: .medium))
                             .foregroundColor(Color(red: 0.19, green: 0.26, blue: 0.35)) // #314158
                     }
                     
                     Text(totalValueText)
                         .font(.system(size: 20, weight: .medium))
                         .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                 }
                 .frame(maxWidth: .infinity)
                 .padding(.vertical, 12)
                 .padding(.horizontal, 12)
                 .background(Color(red: 0.97, green: 0.98, blue: 0.99)) // #f8fafc
                 .cornerRadius(20)
             }
         }
         .padding(24)
         .background(Color.white)
         .cornerRadius(28)
         .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
         .overlay(
             RoundedRectangle(cornerRadius: 28)
                 .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
         )
    }
    
    // MARK: - Status Badge
    private var statusBadge: some View {
        Text(statusText)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(statusColor.textColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(statusColor.backgroundColor)
            .cornerRadius(100)
            .overlay(
                RoundedRectangle(cornerRadius: 100)
                    .stroke(statusColor.borderColor, lineWidth: 1)
            )
    }
    
    // MARK: - Location Card
    private var locationCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.98, blue: 0.92)) // #fffbeb
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "location")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color.orange)
                }
                
                Text("存放位置")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                
                Spacer()
            }
            
            // Location Info
            HStack(spacing: 16) {
                // Main Location
                VStack(alignment: .leading, spacing: 4) {
                    Text("主位置")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text(item.location)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
                
                // Sub Location
                VStack(alignment: .leading, spacing: 4) {
                    Text("子位置")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text(item.subLocation ?? "冷藏室")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - Date Info Card
    private var dateInfoCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.94, green: 0.99, blue: 0.96)) // #f0fdf4
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "calendar")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color.green)
                }
                
                Text("日期信息")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                
                Spacer()
            }
            
            // Date Info Grid
            VStack(spacing: 12) {
                // First Row
                HStack(spacing: 16) {
                    // Purchase Date
                    VStack(alignment: .leading, spacing: 4) {
                        Text("购买日期")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                        
                        Text(purchaseDateText)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    }
                    
                    Spacer()
                    
                    // Production Date
                    VStack(alignment: .leading, spacing: 4) {
                        Text("生产日期")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                        
                        Text(productionDateText)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    }
                    
                    Spacer()
                }
                
                // Second Row
                HStack(spacing: 16) {
                    // Expiry Date
                    VStack(alignment: .leading, spacing: 4) {
                        Text("到期日期")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                        
                        Text(expiryDateText)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(red: 0.91, green: 0.0, blue: 0.07)) // #e7000b
                    }
                    
                    Spacer()
                    
                    // Days Remaining
                    VStack(alignment: .leading, spacing: 4) {
                        Text("剩余天数")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                        
                        Text(daysRemainingText)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(red: 0.88, green: 0.44, blue: 0.0)) // #e17100
                    }
                    
                    Spacer()
                }
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - Consumption Stats Card
    private var consumptionStatsCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.996, green: 0.95, blue: 0.95)) // #fef2f2
                            .frame(width: 32, height: 32)
                        
                        Image(systemName: "chart.line.downtrend.xyaxis")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color.red)
                    }
                    
                    Text("消耗统计")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
                
                // History Button
                Button(action: {
                    // Show history
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 16, weight: .medium))
                        Text("历史记录")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.08, green: 0.37, blue: 0.99)) // #155dfc
                }
            }
            
            // Stats Info
            HStack(spacing: 16) {
                // Average Daily Consumption
                VStack(alignment: .leading, spacing: 4) {
                    Text("平均日消耗")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text("0.5 盒")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
                
                // Estimated Completion
                VStack(alignment: .leading, spacing: 4) {
                    Text("预计用完")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text("2024年2月11日")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
                
                // Auto Consumption
                VStack(alignment: .leading, spacing: 4) {
                    Text("自动消耗")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text("已开启")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - Price Info Card
    private var priceInfoCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.98, green: 0.95, blue: 1.0)) // Light purple background
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "dollarsign.circle")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color.purple)
                }
                
                Text("价格信息")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                
                Spacer()
            }
            
            // Price Info
            HStack(spacing: 16) {
                // Unit Price
                VStack(alignment: .leading, spacing: 4) {
                    Text("单价")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text(unitPriceText)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
                
                // Total Value
                VStack(alignment: .leading, spacing: 4) {
                    Text("总价值")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    
                    Text(totalValueText)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                }
                
                Spacer()
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - Computed Properties
    private var statusText: String {
        if let expiryDate = item.expiryDate {
            let daysUntilExpiry = Calendar.current.dateComponents([.day], from: Date(), to: expiryDate).day ?? 0
            
            if daysUntilExpiry < 0 {
                return "已过期"
            } else if daysUntilExpiry == 0 {
                return "今天过期"
            } else if daysUntilExpiry == 1 {
                return "明天过期"
            } else if daysUntilExpiry <= 3 {
                return "\(daysUntilExpiry)天后过期"
            } else {
                return "正常"
            }
        }
        return item.status?.displayName ?? "正常"
    }
    
    private var statusColor: (backgroundColor: Color, textColor: Color, borderColor: Color) {
        if let expiryDate = item.expiryDate {
            let daysUntilExpiry = Calendar.current.dateComponents([.day], from: Date(), to: expiryDate).day ?? 0
            
            if daysUntilExpiry <= 1 {
                return (
                    backgroundColor: Color(red: 1.0, green: 0.98, blue: 0.92), // #fffbeb
                    textColor: Color(red: 0.73, green: 0.30, blue: 0.0), // #bb4d00
                    borderColor: Color(red: 0.996, green: 0.90, blue: 0.52) // #fee685
                )
            }
        }
        return (
            backgroundColor: Color(red: 0.94, green: 0.99, blue: 0.96), // #f0fdf4
            textColor: Color(red: 0.0, green: 0.5, blue: 0.0),
            borderColor: Color(red: 0.7, green: 0.9, blue: 0.7)
        )
    }
    
    private var totalValueText: String {
        if let price = item.price {
            let totalValue = price * Double(item.quantity)
            return String(format: "¥%.1f", totalValue)
        }
        return "¥25.8"
    }
    
    private var unitPriceText: String {
        if let price = item.price {
            return String(format: "¥%.1f / %@", price, item.unit)
        }
        return "¥12.9 / 盒"
    }
    
    private var purchaseDateText: String {
        if let purchaseDate = item.purchaseDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy年M月d日"
            formatter.locale = Locale(identifier: "zh_CN")
            return formatter.string(from: purchaseDate)
        }
        return "2024年1月15日"
    }
    
    private var productionDateText: String {
        if let productionDate = item.productionDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy年M月d日"
            formatter.locale = Locale(identifier: "zh_CN")
            return formatter.string(from: productionDate)
        }
        return "2024年1月10日"
    }
    
    private var expiryDateText: String {
        if let expiryDate = item.expiryDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy年M月d日"
            formatter.locale = Locale(identifier: "zh_CN")
            return formatter.string(from: expiryDate)
        }
        return "2024年2月9日"
    }
    
    private var daysRemainingText: String {
        if let expiryDate = item.expiryDate {
            let daysUntilExpiry = Calendar.current.dateComponents([.day], from: Date(), to: expiryDate).day ?? 0
            
            if daysUntilExpiry < 0 {
                return "已过期"
            } else if daysUntilExpiry == 0 {
                return "今天"
            } else {
                return "\(daysUntilExpiry) 天"
            }
        }
        return "1 天"
    }
    
    // MARK: - Helper Methods
    private func deleteItem() {
        itemViewModel.deleteItem(item)
    }
}

// MARK: - Supporting Views
struct ConsumptionSheetView: View {
    let item: Item
    @Binding var quantity: Int
    let onConsume: (Int) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Item Info
                VStack(spacing: 8) {
                    Text(item.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("当前数量: \(Int(item.quantity)) \(item.unit)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                // Quantity Selector
                VStack(spacing: 16) {
                    Text("消耗数量")
                        .font(.headline)
                    
                    HStack(spacing: 20) {
                        Button(action: {
                            if quantity > 1 {
                                quantity -= 1
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title)
                                .foregroundColor(quantity > 1 ? .blue : .gray)
                        }
                        .disabled(quantity <= 1)
                        
                        Text("\(quantity)")
                            .font(.title)
                            .fontWeight(.bold)
                            .frame(minWidth: 60)
                        
                        Button(action: {
                            if quantity < Int(item.quantity) {
                                quantity += 1
                            }
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundColor(quantity < Int(item.quantity) ? .blue : .gray)
                        }
                        .disabled(quantity >= Int(item.quantity))
                    }
                    
                    Text(item.unit)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Confirm Button
                Button(action: {
                    onConsume(quantity)
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Text("确认消耗")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.orange)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .navigationTitle("消耗物品")
            .navigationBarItems(
                trailing: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
        .onAppear {
            quantity = min(1, Int(item.quantity))
        }
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let displayDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }()
    
    static let displayDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }()
}

// MARK: - Preview
struct ItemDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleItem = Item(
            id: 1,
            userId: 1,
            name: "纯牛奶",
            category: ItemCategory.food,
            brand: "伊利",
            quantity: 2,
            unit: "盒",
            price: 12.9,
            purchaseDate: Calendar.current.date(byAdding: .day, value: -5, to: Date()),
            productionDate: Calendar.current.date(byAdding: .day, value: -10, to: Date()),
            shelfLife: 30,
            shelfLifeUnit: "天",
            expiryDate: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
            location: "冰箱",
            subLocation: "冷藏室",
            notes: nil,
            images: nil,
            barcode: nil,
            tags: nil,
            consumptionRate: nil,
            aiRecognition: nil,
            autoConsumption: nil,
            isRestocked: nil,
            isProcessed: nil,
            status: .normal,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        NavigationView {
            ItemDetailView(item: sampleItem)
                .environmentObject(ItemViewModel())
        }
    }
}