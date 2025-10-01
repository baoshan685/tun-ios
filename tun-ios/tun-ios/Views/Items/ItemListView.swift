import SwiftUI
import Foundation

struct ItemListView: View {
    @EnvironmentObject var itemViewModel: ItemViewModel
    @State private var searchText = ""
    @State private var selectedCategory: ItemCategory?
    @State private var showingAddItem = false
    @State private var refreshID = UUID()
    @State private var isRefreshing = false
    @State private var showingError = false
    @State private var errorMessage = ""
    
    // 简化的分类选项，匹配Figma设计
    private let categories: [ItemCategory] = [.food, .daily, .medicine]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景色 - 匹配Figma设计，确保覆盖整个屏幕包括安全区域
                Color(red: 0.97, green: 0.98, blue: 0.99) // #f8fafc
                    .ignoresSafeArea(.all)
                
                VStack(spacing: 0) {
                    // 自定义导航栏 - 添加顶部安全区域padding
                    customNavigationBar
                        .padding(.top, geometry.safeAreaInsets.top)
                    
                    // 搜索和筛选区域
                    searchAndFilterSection
                        .padding(.top, 16)
                    
                    // 物品列表
                    itemListSection
                        .refreshable {
                            await refreshItems()
                        }
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingAddItem) {
            AddItemView()
                .environmentObject(itemViewModel)
        }
        .overlay(
            Group {
                if showingError {
                    VStack {
                        Spacer()
                        ErrorToastView(message: errorMessage) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                showingError = false
                            }
                        }
                        .padding(16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
        )
        .onReceive(itemViewModel.$errorMessage) { message in
            if let message = message, !message.isEmpty {
                errorMessage = message
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                    showingError = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        showingError = false
                    }
                }
            }
        }
    }
    
    // MARK: - Custom Navigation Bar
    private var customNavigationBar: some View {
        HStack {
            // 标题
            Text("物品管理")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
            
            Spacer()
            
            // 添加按钮
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showingAddItem = true
                }
            }) {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(Color(red: 0.94, green: 0.96, blue: 1.0)) // #eff6ff
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .padding(.top, 8)
        .background(
            Rectangle()
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 1, x: 0, y: 1)
        )
    }
    
    // MARK: - Search and Filter Section
    private var searchAndFilterSection: some View {
        VStack(spacing: 16) {
            // 搜索栏
            searchBar
            
            // 分类筛选按钮
            categoryFilterButtons
        }
        .padding(.horizontal, 16)
    }
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            // 搜索图标
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
            
            // 搜索输入框
            TextField("搜索物品...", text: $searchText)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
            
            Spacer()
            
            // 扫描按钮
            Button(action: {
                // TODO: 实现扫描功能
            }) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 16))
                    .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
        )
    }
    
    private var categoryFilterButtons: some View {
        HStack(spacing: 12) {
            // 全部按钮
            CategoryButton(
                title: "全部",
                isSelected: selectedCategory == nil,
                action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedCategory = nil
                    }
                }
            )
            
            // 分类按钮
            ForEach(categories, id: \.self) { category in
                CategoryButton(
                    title: category.displayName,
                    isSelected: selectedCategory == category,
                    action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                    }
                )
            }
            
            Spacer()
        }
    }
    
    // MARK: - Item List Section
    private var itemListSection: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredItems, id: \.id) { item in
                    NavigationLink(destination: ItemDetailView(item: item).environmentObject(itemViewModel)) {
                        FigmaItemCard(item: item)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 100) // 为底部导航栏留出空间
        }
    }
    
    // MARK: - Computed Properties
    private var filteredItems: [Item] {
        var items = itemViewModel.items
        
        // 搜索过滤
        if !searchText.isEmpty {
            items = items.filter { item in
                item.name.localizedCaseInsensitiveContains(searchText) ||
                item.brand?.localizedCaseInsensitiveContains(searchText) == true ||
                item.location.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // 分类过滤
        if let category = selectedCategory {
            items = items.filter { $0.category == category }
        }
        
        return items
    }
    
    // MARK: - Helper Methods
    private func refreshItems() async {
        isRefreshing = true
        await withCheckedContinuation { continuation in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                itemViewModel.loadItems()
                refreshID = UUID()
                isRefreshing = false
                continuation.resume()
            }
        }
    }
}

// MARK: - Category Button
struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color(red: 0.08, green: 0.36, blue: 0.99) : Color.white) // #155dfc : white
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(isSelected ? Color.clear : Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e2e8f0
                        )
                        .shadow(
                            color: isSelected ? Color.black.opacity(0.1) : Color.black.opacity(0.05),
                            radius: isSelected ? 3 : 1,
                            x: 0,
                            y: isSelected ? 2 : 1
                        )
                )
        }
    }
}

// MARK: - Figma Item Card
struct FigmaItemCard: View {
    let item: Item
    
    var body: some View {
        HStack(spacing: 12) {
            // 左侧图标
            ZStack {
                Circle()
                    .fill(Color(red: 0.97, green: 0.98, blue: 0.99)) // #f8fafc
                    .frame(width: 48, height: 48)
                
                if let imageUrl = item.images?.first, !imageUrl.isEmpty {
                    AsyncImage(url: URL(string: imageUrl)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        // 使用新的图标系统
                        Image(systemName: item.iconName)
                            .font(.system(size: 20))
                            .foregroundColor(item.iconColor)
                    }
                    .frame(width: 48, height: 48)
                    .clipShape(Circle())
                } else {
                    // 使用新的图标系统替代emoji
                    Image(systemName: item.iconName)
                        .font(.system(size: 20))
                        .foregroundColor(item.iconColor)
                }
            }
            
            // 中间信息
            VStack(alignment: .leading, spacing: 4) {
                // 物品名称
                Text(item.name)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    .lineLimit(1)
                
                // 详细信息
                Text(itemDetailsText)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                    .lineLimit(1)
            }
            
            Spacer()
            
            // 右侧状态标签
            statusBadge
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 28)
                        .stroke(Color(red: 0.95, green: 0.96, blue: 0.97), lineWidth: 1) // #f1f5f9
                )
                .shadow(
                    color: Color.black.opacity(0.1),
                    radius: 3,
                    x: 0,
                    y: 1
                )
        )
    }
    
    private var itemDetailsText: String {
        let location = item.location.isEmpty ? "未设置" : item.location
        let quantity = formatQuantity(item.quantity)
        let unit = item.unit
        let status = getStatusText()
        
        return "\(location) · \(quantity)\(unit) · \(status)"
    }
    
    private var statusBadge: some View {
        Text(getStatusDisplayText())
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(statusTextColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(statusBackgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(statusBorderColor, lineWidth: 1)
                    )
            )
    }
    
    private func getStatusText() -> String {
        if let status = item.status {
            switch status {
            case .expiring, .expiringSoon:
                return "明天过期"
            case .lowStock:
                return "库存不足"
            default:
                return "正常"
            }
        }
        return "正常"
    }
    
    private func getStatusDisplayText() -> String {
        if let status = item.status {
            switch status {
            case .expiring, .expiringSoon:
                return "即将过期"
            case .lowStock:
                return "库存不足"
            default:
                return "正常"
            }
        }
        return "正常"
    }
    
    private var statusBackgroundColor: Color {
        if let status = item.status {
            switch status {
            case .expiring, .expiringSoon:
                return Color(red: 1.0, green: 0.98, blue: 0.92) // #fffbeb
            case .lowStock:
                return Color(red: 0.996, green: 0.95, blue: 0.95) // #fef2f2
            default:
                return Color(red: 0.94, green: 0.99, blue: 0.96) // #f0fdf4
            }
        }
        return Color(red: 0.94, green: 0.99, blue: 0.96) // #f0fdf4
    }
    
    private var statusTextColor: Color {
        if let status = item.status {
            switch status {
            case .expiring, .expiringSoon:
                return Color(red: 0.73, green: 0.30, blue: 0.0) // #bb4d00
            case .lowStock:
                return Color(red: 0.76, green: 0.0, blue: 0.03) // #c10007
            default:
                return Color(red: 0.0, green: 0.51, blue: 0.21) // #008236
            }
        }
        return Color(red: 0.0, green: 0.51, blue: 0.21) // #008236
    }
    
    private var statusBorderColor: Color {
        if let status = item.status {
            switch status {
            case .expiring, .expiringSoon:
                return Color(red: 0.996, green: 0.90, blue: 0.52) // #fee685
            case .lowStock:
                return Color(red: 1.0, green: 0.79, blue: 0.79) // #ffc9c9
            default:
                return Color(red: 0.73, green: 0.97, blue: 0.81) // #b9f8cf
            }
        }
        return Color(red: 0.73, green: 0.97, blue: 0.81) // #b9f8cf
    }
    
    private func formatQuantity(_ quantity: Double) -> String {
        if quantity.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(quantity))
        } else {
            return String(format: "%.1f", quantity)
        }
    }
}

// MARK: - Error Toast View
struct ErrorToastView: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.white)
                .font(.headline)
            
            Text(message)
                .foregroundColor(.white)
                .font(.system(size: 16))
                .multilineTextAlignment(.leading)
            
            Spacer()
            
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .foregroundColor(.white)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.red)
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        )
    }
}

#Preview {
    ItemListView()
        .environmentObject(ItemViewModel())
}