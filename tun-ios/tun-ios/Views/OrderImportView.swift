//
//  OrderImportView.swift
//  Order Import Technical Verification
//
//  Created by Assistant on 2025-09-18.
//

import SwiftUI
import WebKit

struct OrderImportView: View {
    // MARK: - State
    @StateObject private var viewModel = OrderImportViewModel()
    @State private var showPlatformSelection = false
    @State private var showSettings = false
    @State private var showOrderPreview = false
    @State private var selectedPlatform: PlatformType = .unknown
    @State private var keyboardHeight: CGFloat = 0
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 顶部工具栏
                topToolbar
                
                // 主要内容区域
                if viewModel.isLoading && viewModel.extractedOrders.isEmpty {
                    loadingView
                } else if !viewModel.extractedOrders.isEmpty {
                    orderResultsView
                } else {
                    webViewContainer
                        .padding(.bottom, keyboardHeight)
                }
                
                // 底部控制栏
                bottomControls
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
                if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        keyboardHeight = frame.height
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(.easeInOut(duration: 0.25)) {
                    keyboardHeight = 0
                }
            }
            .navigationTitle("订单导入")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showPlatformSelection = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showPlatformSelection) {
                PlatformSelectionView(
                    selectedPlatform: $selectedPlatform,
                    onPlatformSelected: { platform in
                        viewModel.loadPlatformOrderPage(platform)
                        showPlatformSelection = false
                    }
                )
            }
            .sheet(isPresented: $showSettings) {
                ImportSettingsView(viewModel: viewModel)
            }
            .sheet(isPresented: $showOrderPreview) {
                OrderPreviewView(orders: viewModel.extractedOrders, viewModel: viewModel)
            }
            .alert("错误", isPresented: .constant(viewModel.errorMessage != nil)) {
                Button("确定") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Top Toolbar
    private var topToolbar: some View {
        VStack(spacing: 8) {
            HStack {
                // 后退按钮
                Button(action: { viewModel.goBack() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(viewModel.canGoBack ? .primary : .secondary)
                }
                .disabled(!viewModel.canGoBack)
                
                // 前进按钮
                Button(action: { viewModel.goForward() }) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(viewModel.canGoForward ? .primary : .secondary)
                }
                .disabled(!viewModel.canGoForward)
                
                // 刷新按钮
                Button(action: { viewModel.reload() }) {
                    Image(systemName: "arrow.clockwise")
                }
                
                // 停止按钮
                if viewModel.isLoading {
                    Button(action: { viewModel.stopLoading() }) {
                        Image(systemName: "xmark")
                    }
                }
                
                Spacer()
                
                // 平台指示器
                if viewModel.detectedPlatform != .unknown {
                    HStack(spacing: 4) {
                        Text(viewModel.getPlatformIcon(for: viewModel.detectedPlatform))
                        Text(viewModel.detectedPlatform.displayName)
                            .font(.caption)
                            .foregroundColor(viewModel.getPlatformColor(for: viewModel.detectedPlatform))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(viewModel.getPlatformColor(for: viewModel.detectedPlatform).opacity(0.1))
                    .cornerRadius(12)
                }
                
                Spacer()
                
                // 检测平台按钮
                Button(action: { viewModel.detectPlatform() }) {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        Text("检测")
                    }
                    .font(.caption)
                }
                .disabled(viewModel.currentURL == nil)
            }
            .padding(.horizontal)
            
            // URL地址栏
            HStack {
                TextField("输入网址或选择平台", text: .constant(viewModel.currentURL?.absoluteString ?? ""))
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .font(.caption)
                
                Button("前往") {
                    if let url = viewModel.currentURL {
                        viewModel.loadURL(url.absoluteString)
                    }
                }
                .font(.caption)
                .disabled(viewModel.currentURL == nil)
            }
            .padding(.horizontal)
            
            Divider()
        }
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - WebView Container
    private var webViewContainer: some View {
        WebViewContainer(webView: viewModel.getWebView())
            .edgesIgnoringSafeArea(.all)
            .overlay(
                Group {
                    if viewModel.isLoading {
                        VStack {
                            ProgressView()
                            Text("加载中...")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.1))
                    }
                }
            )
    }
    
    // MARK: - Loading View
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("正在处理...")
                .font(.headline)
            
            Text(viewModel.importProgress > 0 ? String(format: "%.0f%%", viewModel.importProgress * 100) : "")
                .font(.caption)
                .foregroundColor(.secondary)
            
            if viewModel.detectedPlatform != .unknown {
                HStack {
                    Text(viewModel.getPlatformIcon(for: viewModel.detectedPlatform))
                    Text(viewModel.detectedPlatform.displayName)
                    Text("订单提取中...")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Order Results View
    private var orderResultsView: some View {
        VStack(spacing: 0) {
            // 结果统计
            resultsSummary
            
            Divider()
            
            // 订单列表
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.extractedOrders) { order in
                        OrderCardView(order: order, viewModel: viewModel)
                    }
                }
                .padding()
            }
        }
    }
    
    // MARK: - Results Summary
    private var resultsSummary: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("提取结果")
                    .font(.headline)
                
                let stats = viewModel.getImportStatistics()
                Text("共 \(stats.totalOrders) 个订单，总金额 \(viewModel.formatAmount(stats.totalAmount))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(spacing: 8) {
                Button("导入所有") {
                    viewModel.startBatchImport()
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isImporting)
                
                Button("清空") {
                    viewModel.clearExtractedOrders()
                }
                .buttonStyle(.bordered)
                .disabled(viewModel.isImporting || viewModel.extractedOrders.isEmpty)
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - Bottom Controls
    private var bottomControls: some View {
        HStack(spacing: 16) {
            // 提取订单按钮
            Button(action: { viewModel.extractOrders() }) {
                HStack {
                    Image(systemName: "square.and.arrow.down")
                    Text("提取订单")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canExtractOrders())
            
            // 查看订单按钮
            if !viewModel.extractedOrders.isEmpty {
                Button(action: { showOrderPreview = true }) {
                    HStack {
                        Image(systemName: "eye")
                        Text("查看订单 (\(viewModel.extractedOrders.count))")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
    }
}

// MARK: - WebView Container
struct WebViewContainer: UIViewRepresentable {
    let webView: WKWebView?
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = webView ?? WKWebView()
        webView.translatesAutoresizingMaskIntoConstraints = false
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        // Ensure the web view fills its container
        if let superview = uiView.superview {
            NSLayoutConstraint.activate([
                uiView.leadingAnchor.constraint(equalTo: superview.leadingAnchor),
                uiView.trailingAnchor.constraint(equalTo: superview.trailingAnchor),
                uiView.topAnchor.constraint(equalTo: superview.topAnchor),
                uiView.bottomAnchor.constraint(equalTo: superview.bottomAnchor)
            ])
        }
    }
}

// MARK: - Platform Selection View
struct PlatformSelectionView: View {
    @Binding var selectedPlatform: PlatformType
    let onPlatformSelected: (PlatformType) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List(PlatformType.allCases, id: \.self) { platform in
                if platform != .unknown {
                    Button(action: {
                        selectedPlatform = platform
                        onPlatformSelected(platform)
                    }) {
                        HStack {
                            Text(platformIcon(for: platform))
                                .font(.title2)
                            
                            VStack(alignment: .leading) {
                                Text(platform.displayName)
                                    .font(.headline)
                                
                                Text(platformDescription(for: platform))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("选择电商平台")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func platformIcon(for platform: PlatformType) -> String {
        switch platform {
        case .taobao: return "🛒"
        case .tmall: return "🛍️"
        case .jd: return "📦"
        case .pdd: return "🎯"
        case .suning: return "🏪"
        case .kaola: return "🌍"
        case .unknown: return "❓"
        }
    }
    
    private func platformDescription(for platform: PlatformType) -> String {
        switch platform {
        case .taobao: return "淘宝网订单导入"
        case .tmall: return "天猫商城订单导入"
        case .jd: return "京东商城订单导入"
        case .pdd: return "拼多多订单导入"
        case .suning: return "苏宁易购订单导入"
        case .kaola: return "考拉海购订单导入"
        case .unknown: return "未知平台"
        }
    }
}

// MARK: - Import Settings View
struct ImportSettingsView: View {
    @ObservedObject var viewModel: OrderImportViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("导入设置")) {
                    Toggle("自动检测平台", isOn: $viewModel.autoDetectPlatform)
                    
                    Toggle("跳过已存在订单", isOn: $viewModel.skipExistingOrders)
                    
                    Toggle("导入商品图片", isOn: $viewModel.importWithImages)
                }
                
                Section(header: Text("支持的平台")) {
                    ForEach(PlatformType.allCases, id: \.self) { platform in
                        if platform != .unknown {
                            HStack {
                                Text(viewModel.getPlatformIcon(for: platform))
                                Text(platform.displayName)
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }
                
                Section(header: Text("使用说明")) {
                    Text("1. 选择电商平台并登录")
                    Text("2. 访问订单页面")
                    Text("3. 点击'提取订单'按钮")
                    Text("4. 预览并导入订单数据")
                }
            }
            .navigationTitle("导入设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("完成") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Order Card View
struct OrderCardView: View {
    let order: Order
    let viewModel: OrderImportViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 订单头部
            HStack {
                // 平台图标和名称
                HStack(spacing: 4) {
                    Text(viewModel.getPlatformIcon(for: order.platform))
                    Text(order.platform.displayName)
                        .font(.caption)
                        .foregroundColor(viewModel.getPlatformColor(for: order.platform))
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(viewModel.getPlatformColor(for: order.platform).opacity(0.1))
                .cornerRadius(8)
                
                Spacer()
                
                // 订单状态
                Text(viewModel.formatOrderStatus(order.orderStatus))
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(viewModel.getOrderStatusColor(order.orderStatus).opacity(0.1))
                    .foregroundColor(viewModel.getOrderStatusColor(order.orderStatus))
                    .cornerRadius(8)
            }
            
            // 订单信息
            VStack(alignment: .leading, spacing: 4) {
                Text("订单号: \(order.orderNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if let shopName = order.shopName {
                    Text("店铺: \(shopName)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Text("下单时间: \(formatDate(order.orderDate))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Divider()
            
            // 商品列表
            VStack(alignment: .leading, spacing: 4) {
                Text("商品列表:")
                    .font(.caption)
                    .fontWeight(.medium)
                
                ForEach(Array(order.items.prefix(3)), id: \.id) { item in
                    HStack {
                        Text("• \(item.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text("\(item.quantity)件 × \(viewModel.formatAmount(item.price))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if order.items.count > 3 {
                    Text("... 还有 \(order.items.count - 3) 个商品")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Divider()
            
            // 订单金额
            HStack {
                Spacer()
                Text("总计: \(viewModel.formatAmount(order.totalAmount))")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

// MARK: - Order Preview View
struct OrderPreviewView: View {
    let orders: [Order]
    let viewModel: OrderImportViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                ForEach(orders) { order in
                    Section(header: Text("订单号: \(order.orderNumber)")) {
                        // 订单基本信息
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("平台")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(order.platform.displayName)
                            }
                            
                            HStack {
                                Text("购买日期")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(formatDate(order.orderDate))
                            }
                            
                            HStack {
                                Text("订单状态")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(viewModel.formatOrderStatus(order.orderStatus))
                                    .foregroundColor(viewModel.getOrderStatusColor(order.orderStatus))
                            }
                            
                            HStack {
                                Text("总金额")
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(viewModel.formatAmount(order.totalAmount))
                                    .fontWeight(.semibold)
                            }
                            
                            if let shopName = order.shopName {
                                HStack {
                                    Text("店铺")
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text(shopName)
                                }
                            }
                        }
                        
                        // 商品列表
                        VStack(alignment: .leading, spacing: 4) {
                            Text("商品列表")
                                .font(.headline)
                                .padding(.top, 8)
                            
                            ForEach(order.items) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        
                                        HStack {
                                            if let category = item.category, !category.isEmpty {
                                                Text(category)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                            if let brand = item.brand, !brand.isEmpty {
                                                Text("•")
                                                    .foregroundColor(.secondary)
                                                Text(brand)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                            Text("•")
                                                .foregroundColor(.secondary)
                                            Text(formattedQuantity(item))
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text(viewModel.formatAmount(item.price))
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                        
                                        Text(viewModel.formatAmount(item.totalPrice))
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .navigationTitle("提取的订单")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("导入全部") {
                        viewModel.startBatchImport()
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(orders.isEmpty)
                }
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    private func formattedQuantity(_ item: OrderItem) -> String {
        let quantity = String(item.quantity)
        let unit = item.unit ?? ""
        return quantity + unit
    }
}

#Preview {
    OrderImportView()
}