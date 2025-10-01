//
//  WebService.swift
//  Order Import Technical Verification
//
//  Created by Assistant on 2025-09-18.
//

import Foundation
import Combine
import WebKit

// MARK: - Platform Types
enum PlatformType: String, CaseIterable, Codable {
    case taobao = "taobao"
    case tmall = "tmall"
    case jd = "jd"
    case pdd = "pdd"
    case suning = "suning"
    case kaola = "kaola"
    case unknown = "unknown"
    
    var displayName: String {
        switch self {
        case .taobao: return "淘宝"
        case .tmall: return "天猫"
        case .jd: return "京东"
        case .pdd: return "拼多多"
        case .suning: return "苏宁易购"
        case .kaola: return "考拉海购"
        case .unknown: return "未知平台"
        }
    }
    
    var orderPagePatterns: [String] {
        switch self {
        case .taobao:
            return [
                "buyer\\.taobao\\.com",
                "trade\\.taobao\\.com"
            ]
        case .tmall:
            return [
                "order\\.tmall\\.com",
                "buyer\\.tmall\\.com"
            ]
        case .jd:
            return [
                "order\\.jd\\.com",
                "cart\\.jd\\.com"
            ]
        case .pdd:
            return [
                "yangkeduo\\.com",
                "mobile\\.pinduoduo\\.com"
            ]
        case .suning:
            return [
                "order\\.suning\\.com",
                "my\\.suning\\.com"
            ]
        case .kaola:
            return [
                "order\\.kaola\\.com",
                "my\\.kaola\\.com"
            ]
        case .unknown:
            return []
        }
    }
}

// MARK: - Order Models
struct OrderItem: Codable, Identifiable {
    let id: String
    let name: String
    let quantity: Int
    let price: Double
    let totalPrice: Double
    let skuId: String?
    let imageUrl: String?
    let category: String?
    let brand: String?
    let unit: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, quantity, price, totalPrice
        case skuId = "sku_id"
        case imageUrl = "image_url"
        case category, brand, unit
    }
}

struct ShippingInfo: Codable {
    let recipient: String?
    let phone: String?
    let address: String?
    let trackingNumber: String?
    let shippingMethod: String?
    
    enum CodingKeys: String, CodingKey {
        case recipient, phone, address
        case trackingNumber = "tracking_number"
        case shippingMethod = "shipping_method"
    }
}

struct PaymentInfo: Codable {
    let paymentMethod: String?
    let paymentTime: Date?
    let amount: Double?
    let status: String?
    
    enum CodingKeys: String, CodingKey {
        case paymentMethod = "payment_method"
        case paymentTime = "payment_time"
        case amount, status
    }
}

enum OrderStatus: String, Codable {
    case pending = "pending"
    case paid = "paid"
    case shipped = "shipped"
    case delivered = "delivered"
    case completed = "completed"
    case cancelled = "cancelled"
    case refunded = "refunded"
    case unknown = "unknown"
    
    var displayName: String {
        switch self {
        case .pending: return "待付款"
        case .paid: return "待发货"
        case .shipped: return "待收货"
        case .delivered: return "已送达"
        case .completed: return "已完成"
        case .cancelled: return "已取消"
        case .refunded: return "已退款"
        case .unknown: return "未知状态"
        }
    }
}

struct Order: Codable, Identifiable {
    let id: String
    let platform: PlatformType
    let orderNumber: String
    let orderDate: Date
    let orderStatus: OrderStatus
    let totalAmount: Double
    let shopName: String?
    let items: [OrderItem]
    let shippingInfo: ShippingInfo?
    let paymentInfo: PaymentInfo?
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, platform, orderNumber, orderDate, orderStatus
        case totalAmount, shopName, items, shippingInfo, paymentInfo
        case createdAt, updatedAt
    }
    
    init(id: String, platform: PlatformType, orderNumber: String, orderDate: Date, orderStatus: OrderStatus, totalAmount: Double, shopName: String?, items: [OrderItem], shippingInfo: ShippingInfo?, paymentInfo: PaymentInfo?, createdAt: Date, updatedAt: Date) {
        self.id = id
        self.platform = platform
        self.orderNumber = orderNumber
        self.orderDate = orderDate
        self.orderStatus = orderStatus
        self.totalAmount = totalAmount
        self.shopName = shopName
        self.items = items
        self.shippingInfo = shippingInfo
        self.paymentInfo = paymentInfo
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        platform = try container.decode(PlatformType.self, forKey: .platform)
        orderNumber = try container.decode(String.self, forKey: .orderNumber)
        
        // 处理日期字段
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let orderDateString = try? container.decode(String.self, forKey: .orderDate),
           let orderDate = dateFormatter.date(from: orderDateString) {
            self.orderDate = orderDate
        } else {
            self.orderDate = Date()
        }
        
        orderStatus = try container.decode(OrderStatus.self, forKey: .orderStatus)
        totalAmount = try container.decode(Double.self, forKey: .totalAmount)
        shopName = try container.decodeIfPresent(String.self, forKey: .shopName)
        items = try container.decode([OrderItem].self, forKey: .items)
        shippingInfo = try container.decodeIfPresent(ShippingInfo.self, forKey: .shippingInfo)
        paymentInfo = try container.decodeIfPresent(PaymentInfo.self, forKey: .paymentInfo)
        
        if let createdAtString = try? container.decode(String.self, forKey: .createdAt),
           let createdAt = dateFormatter.date(from: createdAtString) {
            self.createdAt = createdAt
        } else {
            self.createdAt = Date()
        }
        
        if let updatedAtString = try? container.decode(String.self, forKey: .updatedAt),
           let updatedAt = dateFormatter.date(from: updatedAtString) {
            self.updatedAt = updatedAt
        } else {
            self.updatedAt = Date()
        }
    }
}

// MARK: - Web Service Error
enum WebServiceError: Error, LocalizedError {
    case webViewNotInitialized
    case pageNotLoaded
    case platformNotSupported
    case extractionFailed(String)
    case networkError(Error)
    case timeout
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .webViewNotInitialized:
            return "WebView未初始化"
        case .pageNotLoaded:
            return "页面未加载完成"
        case .platformNotSupported:
            return "该平台暂不支持"
        case .extractionFailed(let message):
            return "数据提取失败: \(message)"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .timeout:
            return "请求超时"
        case .unknown(let error):
            return "未知错误: \(error.localizedDescription)"
        }
    }
}

// MARK: - Web Service Delegate
protocol WebServiceDelegate: AnyObject {
    func webService(_ service: WebService, didDetectPlatform platform: PlatformType)
    func webService(_ service: WebService, didUpdateProgress progress: Double)
    func webService(_ service: WebService, didExtractOrder order: Order)
    func webService(_ service: WebService, didFailWithError error: Error)
}

// MARK: - Web Service
class WebService: NSObject, ObservableObject, WKNavigationDelegate, WKScriptMessageHandler {
    
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var currentURL: URL?
    @Published var detectedPlatform: PlatformType = .unknown
    @Published var extractedOrders: [Order] = []
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private var webView: WKWebView?
    private var cancellables = Set<AnyCancellable>()
    private let orderExtractor = OrderExtractor()
    private weak var delegate: WebServiceDelegate?
    
    // MARK: - Initialization
    init(delegate: WebServiceDelegate? = nil) {
        self.delegate = delegate
        super.init()
        setupWebView()
    }
    
    // MARK: - WebView Setup
    private func setupWebView() {
        let configuration = WKWebViewConfiguration()
        let userContentController = WKUserContentController()
        
        // 添加消息处理器
        userContentController.add(self, name: "orderExtractorCallback")
        
        configuration.userContentController = userContentController
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        
        // Initialize with a proper frame size
        webView = WKWebView(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.height), configuration: configuration)
        webView?.navigationDelegate = self
        webView?.translatesAutoresizingMaskIntoConstraints = false
        
        // 配置用户代理
        if let webView = webView {
            webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 Safari/604.1"
        }
    }
    
    // MARK: - Public Methods
    func loadURL(_ url: URL) {
        guard let webView = webView else {
            handleError(WebServiceError.webViewNotInitialized)
            return
        }
        
        isLoading = true
        currentURL = url
        errorMessage = nil
        
        webView.load(URLRequest(url: url))
    }
    
    func detectPlatform(from url: URL) -> PlatformType {
        let urlString = url.absoluteString.lowercased()
        
        for platform in PlatformType.allCases {
            if platform == .unknown { continue }
            
            for pattern in platform.orderPagePatterns {
                if urlString.contains(pattern) {
                    return platform
                }
            }
        }
        
        return .unknown
    }
    
    func extractOrderData() {
        guard let webView = webView else {
            handleError(WebServiceError.webViewNotInitialized)
            return
        }
        
        guard detectedPlatform != .unknown else {
            handleError(WebServiceError.platformNotSupported)
            return
        }
        
        let extractScript = orderExtractor.getExtractionScript(for: detectedPlatform)
        
        // 先尝试一个简单的测试脚本
        let testScript = "document.readyState"
        webView.evaluateJavaScript(testScript) { [weak self] readyState, error in
            if let error = error {
                print("检查页面状态失败: \(error.localizedDescription)")
                self?.handleError(WebServiceError.extractionFailed("页面状态检查失败"))
                return
            }
            
            print("页面准备状态: \(String(describing: readyState))")
            
            // 延迟执行，确保页面完全加载
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                print("开始执行提取脚本...")
                webView.evaluateJavaScript(extractScript) { result, error in
                    if let error = error {
                        print("JavaScript执行错误: \(error.localizedDescription)")
                        print("错误详情: \(error)")
                        self?.handleError(WebServiceError.extractionFailed("JavaScript错误: \(error.localizedDescription)"))
                        return
                    }
                    
                    print("JavaScript执行结果: \(String(describing: result))")
                    
                    guard let dict = result as? [String: Any] else {
                        if result == nil {
                            print("返回结果为null")
                            self?.handleError(WebServiceError.extractionFailed("没有找到订单数据"))
                        } else {
                            print("返回数据格式不正确: \(type(of: result))")
                            // 尝试处理不同类型的结果
                            if let string = result as? String {
                                self?.handleSimpleStringResult(string)
                            } else {
                                self?.handleError(WebServiceError.extractionFailed("数据格式错误: \(type(of: result))"))
                            }
                        }
                        return
                    }
                    
                    self?.processExtractionResult(dict)
                }
            }
        }
    }
    
    func getWebView() -> WKWebView? {
        return webView
    }
    
    func setDetectedPlatform(_ platform: PlatformType) {
        detectedPlatform = platform
    }
    
    // MARK: - Private Methods
    private func handleSimpleStringResult(_ string: String) {
        print("处理字符串结果: \(string.prefix(100))")
        
        // 如果返回的是简单的字符串，尝试从中提取商品信息
        let lines = string.split(separator: "\n")
        var items: [OrderItem] = []
        
        for (index, line) in lines.enumerated() {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmedLine.count > 5 && trimmedLine.count < 100 {
                let item = OrderItem(
                    id: "string_\(index)",
                    name: trimmedLine,
                    quantity: 1,
                    price: 0,
                    totalPrice: 0,
                    skuId: nil,
                    imageUrl: nil,
                    category: "其他",
                    brand: nil,
                    unit: "个"
                )
                items.append(item)
            }
        }
        
        if !items.isEmpty {
            let order = Order(
                id: "string_order",
                platform: detectedPlatform,
                orderNumber: "string_\(Int(Date().timeIntervalSince1970))",
                orderDate: Date(),
                orderStatus: .completed,
                totalAmount: 0,
                shopName: "提取商品",
                items: items,
                shippingInfo: nil,
                paymentInfo: nil,
                createdAt: Date(),
                updatedAt: Date()
            )
            
            extractedOrders.append(order)
            delegate?.webService(self, didExtractOrder: order)
            return
        }
        
        handleError(WebServiceError.extractionFailed("无法从字符串结果中提取商品信息"))
    }
    
    private func processExtractionResult(_ result: [String: Any]) {
        do {
            // 调试：打印原始结果
            print("提取结果: \(result)")
            
            // 检查是否是错误结果
            if let error = result["error"] as? String {
                let details = result["details"] as? [String: Any] ?? [:]
                let suggestions = (details["suggestions"] as? [String]) ?? []
                
                var errorMessage = error
                if !suggestions.isEmpty {
                    errorMessage += "\n建议：\n" + suggestions.joined(separator: "\n")
                }
                
                handleError(WebServiceError.extractionFailed(errorMessage))
                return
            }
            
            // 检查是否是新的验证结果格式
            if let success = result["success"] as? Bool, success {
                processValidatedExtractionResult(result)
                return
            }
            
            let jsonData = try JSONSerialization.data(withJSONObject: result)
            let jsonString = String(data: jsonData, encoding: .utf8) ?? "无法解码"
            print("JSON字符串: \(jsonString)")
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            // 检查是否是新的物品信息格式
                if let platform = result["platform"] as? String,
                   let extractedDateStr = result["extractedDate"] as? String,
                   let items = result["items"] as? [[String: Any]] {
                    
                    print("检测到新的物品信息格式，平台: \(platform)")
                    
                    // 解析提取日期
                    let dateFormatter = ISO8601DateFormatter()
                    let extractedDate = dateFormatter.date(from: extractedDateStr) ?? Date()
                    
                    // 尝试解析订单日期（如果有）
                    var orderDate = extractedDate
                    if let orderDateStr = result["orderDate"] as? String,
                       !orderDateStr.isEmpty {
                        let orderDateFormatter = DateFormatter()
                        orderDateFormatter.dateFormat = "yyyy-MM-dd"
                        orderDateFormatter.locale = Locale(identifier: "zh_CN")
                        if let parsedDate = orderDateFormatter.date(from: orderDateStr) {
                            orderDate = parsedDate
                            print("使用解析的订单日期: \(orderDateStr)")
                        }
                    }
                    
                    // 创建一个订单对象来包含所有物品
                    var orderItems: [OrderItem] = []
                    var totalAmount: Double = 0
                    
                    for itemData in items {
                        if let item = try? decoder.decode(OrderItem.self, from: JSONSerialization.data(withJSONObject: itemData)) {
                            orderItems.append(item)
                            totalAmount += item.totalPrice
                        }
                    }
                    
                    if !orderItems.isEmpty {
                        let order = Order(
                            id: "order_\(Int(Date().timeIntervalSince1970))",
                            platform: PlatformType(rawValue: platform) ?? .unknown,
                            orderNumber: "extracted_\(Int(Date().timeIntervalSince1970))",
                            orderDate: orderDate,
                            orderStatus: .completed,
                            totalAmount: totalAmount,
                            shopName: "拼多多商品",
                            items: orderItems,
                            shippingInfo: nil,
                            paymentInfo: nil,
                            createdAt: extractedDate,
                            updatedAt: Date()
                        )
                        
                        print("成功创建订单，包含 \(orderItems.count) 个物品，订单日期: \(order.orderDate)")
                        extractedOrders.append(order)
                        delegate?.webService(self, didExtractOrder: order)
                    }
            }
            // 尝试传统的订单格式
            else if let order = try? decoder.decode(Order.self, from: jsonData) {
                print("成功解析单个订单: \(order.orderNumber)")
                extractedOrders.append(order)
                delegate?.webService(self, didExtractOrder: order)
            } else if let orders = try? decoder.decode([Order].self, from: jsonData) {
                print("成功解析订单数组: \(orders.count) 个订单")
                extractedOrders.append(contentsOf: orders)
                for order in orders {
                    delegate?.webService(self, didExtractOrder: order)
                }
            } else {
                print("数据解析失败，原始数据: \(jsonString)")
                handleError(WebServiceError.extractionFailed("数据解析失败: \(jsonString.prefix(200))"))
            }
        } catch {
            print("处理提取结果时出错: \(error)")
            handleError(WebServiceError.extractionFailed("处理错误: \(error.localizedDescription)"))
        }
    }
    
    private func processValidatedExtractionResult(_ result: [String: Any]) {
        guard let platform = result["platform"] as? String,
              let totalFound = result["totalFound"] as? Int,
              let validOrders = result["validOrders"] as? Int,
              let ordersData = result["orders"] as? [[String: Any]] else {
            handleError(WebServiceError.extractionFailed("验证结果格式错误"))
            return
        }
        
        print("处理验证结果 - 平台: \(platform), 总计: \(totalFound), 有效: \(validOrders)")
        
        // 处理警告信息
        if let warnings = result["warnings"] as? [[String: Any]], !warnings.isEmpty {
            print("提取警告: \(warnings)")
        }
        
        let decoder = JSONDecoder()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
        
        var processedOrders: [Order] = []
        
        for orderData in ordersData {
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: orderData)
                let order = try decoder.decode(Order.self, from: jsonData)
                processedOrders.append(order)
            } catch {
                print("解析订单失败: \(error)")
                continue
            }
        }
        
        if processedOrders.isEmpty {
            handleError(WebServiceError.extractionFailed("没有成功解析的订单"))
            return
        }
        
        print("成功处理 \(processedOrders.count) 个订单")
        extractedOrders.append(contentsOf: processedOrders)
        
        for order in processedOrders {
            delegate?.webService(self, didExtractOrder: order)
        }
        
        // 显示统计信息
        DispatchQueue.main.async {
            let message = "提取完成：找到 \(totalFound) 个订单，成功处理 \(validOrders) 个"
            // 这里可以通过delegate或者notification发送成功消息
            print(message)
        }
    }
    
    private func handleError(_ error: Error) {
        DispatchQueue.main.async {
            self.isLoading = false
            self.errorMessage = error.localizedDescription
            self.delegate?.webService(self, didFailWithError: error)
        }
    }
    
    // MARK: - WKNavigationDelegate
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isLoading = false
        
        if let url = webView.url {
            currentURL = url
            let platform = detectPlatform(from: url)
            detectedPlatform = platform
            delegate?.webService(self, didDetectPlatform: platform)
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        isLoading = false
        handleError(WebServiceError.networkError(error))
    }
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        isLoading = true
    }
    
    // MARK: - WKScriptMessageHandler
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "orderExtractorCallback" else { return }
        
        if let body = message.body as? [String: Any] {
            processExtractionResult(body)
        }
    }
}

// MARK: - Order Extractor
class OrderExtractor {
    func getExtractionScript(for platform: PlatformType) -> String {
        switch platform {
        case .taobao, .tmall:
            return getTaobaoExtractionScript()
        case .jd:
            return getJDExtractionScript()
        case .pdd:
            return getPDDExtractionScript()
        case .suning:
            return getSuningExtractionScript()
        case .kaola:
            return getKaolaExtractionScript()
        default:
            return ""
        }
    }
    
    private func getTaobaoExtractionScript() -> String {
        return """
        (function() {
            try {
                var orders = [];
                var orderElements = document.querySelectorAll('.order-item, .trade-order');
                
                orderElements.forEach(function(orderEl) {
                    var order = {
                        id: Date.now() + Math.random(),
                        platform: 'taobao',
                        orderNumber: '',
                        orderDate: new Date().toISOString(),
                        orderStatus: 'unknown',
                        totalAmount: 0,
                        shopName: '',
                        items: [],
                        shippingInfo: null,
                        paymentInfo: null,
                        createdAt: new Date().toISOString(),
                        updatedAt: new Date().toISOString()
                    };
                    
                    // 提取订单号
                    var orderNumberEl = orderEl.querySelector('.order-number, .order-no, .trade-no');
                    if (orderNumberEl) {
                        order.orderNumber = orderNumberEl.textContent.trim();
                    }
                    
                    // 提取店铺名称
                    var shopNameEl = orderEl.querySelector('.shop-name, .store-name, .seller-name');
                    if (shopNameEl) {
                        order.shopName = shopNameEl.textContent.trim();
                    }
                    
                    // 提取总金额
                    var amountEl = orderEl.querySelector('.order-total, .total-amount, .order-price');
                    if (amountEl) {
                        var amountText = amountEl.textContent.replace(/[^0-9.]/g, '');
                        order.totalAmount = parseFloat(amountText) || 0;
                    }
                    
                    // 提取商品信息
                    var itemElements = orderEl.querySelectorAll('.item, .product, .goods');
                    itemElements.forEach(function(itemEl) {
                        var item = {
                            id: Date.now() + Math.random(),
                            name: '',
                            quantity: 1,
                            price: 0,
                            totalPrice: 0,
                            skuId: '',
                            imageUrl: '',
                            category: ''
                        };
                        
                        var nameEl = itemEl.querySelector('.item-name, .product-name, .goods-name, .title');
                        if (nameEl) {
                            item.name = nameEl.textContent.trim();
                        }
                        
                        var priceEl = itemEl.querySelector('.item-price, .product-price, .goods-price, .price');
                        if (priceEl) {
                            var priceText = priceEl.textContent.replace(/[^0-9.]/g, '');
                            item.price = parseFloat(priceText) || 0;
                        }
                        
                        var quantityEl = itemEl.querySelector('.item-quantity, .product-quantity, .quantity');
                        if (quantityEl) {
                            var quantityText = quantityEl.textContent.replace(/[^0-9]/g, '');
                            item.quantity = parseInt(quantityText) || 1;
                        }
                        
                        item.totalPrice = item.price * item.quantity;
                        order.items.push(item);
                    });
                    
                    if (order.orderNumber && order.items.length > 0) {
                        orders.push(order);
                    }
                });
                
                if (orders.length > 0) {
                    return orders.length === 1 ? orders[0] : orders;
                }
            } catch (error) {
                console.error('提取失败:', error);
            }
            return null;
        })();
        """
    }
    
    private func getJDExtractionScript() -> String {
        return """
        (function() {
            try {
                var orders = [];
                var orderElements = document.querySelectorAll('.order-item, .order-list-item');
                
                orderElements.forEach(function(orderEl) {
                    var order = {
                        id: Date.now() + Math.random(),
                        platform: 'jd',
                        orderNumber: '',
                        orderDate: new Date().toISOString(),
                        orderStatus: 'unknown',
                        totalAmount: 0,
                        shopName: '',
                        items: [],
                        shippingInfo: null,
                        paymentInfo: null,
                        createdAt: new Date().toISOString(),
                        updatedAt: new Date().toISOString()
                    };
                    
                    // 提取订单号
                    var orderNumberEl = orderEl.querySelector('.order-number, .order-no');
                    if (orderNumberEl) {
                        order.orderNumber = orderNumberEl.textContent.trim();
                    }
                    
                    // 提取店铺名称
                    var shopNameEl = orderEl.querySelector('.shop-name, .store-name');
                    if (shopNameEl) {
                        order.shopName = shopNameEl.textContent.trim();
                    }
                    
                    // 提取总金额
                    var amountEl = orderEl.querySelector('.order-amount, .total-amount');
                    if (amountEl) {
                        var amountText = amountEl.textContent.replace(/[^0-9.]/g, '');
                        order.totalAmount = parseFloat(amountText) || 0;
                    }
                    
                    // 提取商品信息
                    var itemElements = orderEl.querySelectorAll('.product-item, .goods-item');
                    itemElements.forEach(function(itemEl) {
                        var item = {
                            id: Date.now() + Math.random(),
                            name: '',
                            quantity: 1,
                            price: 0,
                            totalPrice: 0,
                            skuId: '',
                            imageUrl: '',
                            category: ''
                        };
                        
                        var nameEl = itemEl.querySelector('.product-name, .goods-name');
                        if (nameEl) {
                            item.name = nameEl.textContent.trim();
                        }
                        
                        var priceEl = itemEl.querySelector('.product-price, .goods-price');
                        if (priceEl) {
                            var priceText = priceEl.textContent.replace(/[^0-9.]/g, '');
                            item.price = parseFloat(priceText) || 0;
                        }
                        
                        item.totalPrice = item.price * item.quantity;
                        order.items.push(item);
                    });
                    
                    if (order.orderNumber && order.items.length > 0) {
                        orders.push(order);
                    }
                });
                
                if (orders.length > 0) {
                    return orders.length === 1 ? orders[0] : orders;
                }
            } catch (error) {
                console.error('提取失败:', error);
            }
            return null;
        })();
        """
    }
    
    private func getPDDExtractionScript() -> String {
        return """
        (function(){
            try{
                console.log('开始提取拼多多订单信息...');
                var pageURL = window.location.href;
                var pageTitle = document.title || '';
                
                // 查找订单元素
                var orderElements = document.querySelectorAll('.order-item, .order-list-item, .order-card, [class*="order"]');
                console.log('找到订单元素数量:', orderElements.length);
                
                var orders = [];
                
                // 如果没有找到标准订单元素，尝试从页面内容中提取
                if (orderElements.length === 0) {
                    console.log('未找到标准订单元素，使用页面内容分析...');
                    return extractFromPageContent();
                }
                
                orderElements.forEach(function(orderEl, index) {
                    try {
                        var order = {
                            id: 'order_' + Date.now() + '_' + index,
                            platform: 'pdd',
                            orderNumber: '',
                            orderDate: '',
                            orderStatus: 'unknown',
                            totalAmount: 0,
                            shopName: '',
                            items: [],
                            shippingInfo: null,
                            paymentInfo: null,
                            createdAt: new Date().toISOString(),
                            updatedAt: new Date().toISOString()
                        };
                        
                        // 提取订单号
                        var orderNumberEl = orderEl.querySelector('.order-number, .order-no, [class*="order-number"]');
                        if (orderNumberEl) {
                            order.orderNumber = orderNumberEl.textContent.trim();
                        }
                        
                        // 提取订单日期 - 查找包含日期的元素
                        var dateElements = orderEl.querySelectorAll('.order-date, .order-time, [class*="date"], [class*="time"]');
                        dateElements.forEach(function(dateEl) {
                            var dateText = dateEl.textContent.trim();
                            // 匹配日期格式：2025-09-09 或 2025/09/09 或 2025年09月09日
                            var dateMatch = dateText.match(/(20\\d{2}[-\\/年]\\d{1,2}[-\\/月]\\d{1,2}[日号]?)/);
                            if (dateMatch) {
                                order.orderDate = dateMatch[1].replace(/[年月]/g, '-').replace(/[日号]/g, '');
                            }
                        });
                        
                        // 如果没有找到日期，尝试从页面内容中提取
                        if (!order.orderDate) {
                            var orderText = orderEl.textContent;
                            var dateMatch = orderText.match(/(20\\d{2}[-\\/年]\\d{1,2}[-\\/月]\\d{1,2}[日号]?)/);
                            if (dateMatch) {
                                order.orderDate = dateMatch[1].replace(/[年月]/g, '-').replace(/[日号]/g, '');
                            }
                        }
                        
                        // 提取店铺名称
                        var shopNameEl = orderEl.querySelector('.shop-name, .store-name, .seller-name, [class*="shop"], [class*="store"]');
                        if (shopNameEl) {
                            order.shopName = shopNameEl.textContent.trim();
                        }
                        
                        // 提取总金额
                        var amountEl = orderEl.querySelector('.order-total, .total-amount, .order-price, [class*="total"], [class*="amount"]');
                        if (amountEl) {
                            var amountText = amountEl.textContent.replace(/[^0-9.]/g, '');
                            order.totalAmount = parseFloat(amountText) || 0;
                        }
                        
                        // 提取商品信息
                        var itemElements = orderEl.querySelectorAll('.item, .product, .goods, .order-item-goods, [class*="item"], [class*="product"], [class*="goods"]');
                        itemElements.forEach(function(itemEl, itemIndex) {
                            var item = {
                                id: 'item_' + Date.now() + '_' + itemIndex,
                                name: '',
                                quantity: 1,
                                price: 0,
                                totalPrice: 0,
                                skuId: '',
                                imageUrl: '',
                                category: '',
                                brand: '',
                                unit: '个'
                            };
                            
                            // 提取商品名称
                            var nameEl = itemEl.querySelector('.item-name, .product-name, .goods-name, .title, [class*="name"], [class*="title"]');
                            if (nameEl) {
                                item.name = nameEl.textContent.trim();
                            }
                            
                            // 如果没有找到名称，尝试从元素文本中提取
                            if (!item.name) {
                                var itemText = itemEl.textContent.trim();
                                if (itemText.length > 0 && itemText.length < 100) {
                                    item.name = itemText;
                                }
                            }
                            
                            // 提取价格
                            var priceEl = itemEl.querySelector('.item-price, .product-price, .goods-price, .price, [class*="price"]');
                            if (priceEl) {
                                var priceText = priceEl.textContent.replace(/[^0-9.]/g, '');
                                item.price = parseFloat(priceText) || 0;
                            }
                            
                            // 提取数量
                            var quantityEl = itemEl.querySelector('.item-quantity, .product-quantity, .quantity, [class*="quantity"]');
                            if (quantityEl) {
                                var quantityText = quantityEl.textContent.replace(/[^0-9]/g, '');
                                item.quantity = parseInt(quantityText) || 1;
                            }
                            
                            // 尝试从文本中提取数量
                            if (item.quantity === 1) {
                                var itemText = itemEl.textContent;
                                var quantityMatch = itemText.match(/x\\s*(\\d+)|\\s*(\\d+)\\s*[个个件份包]/);
                                if (quantityMatch) {
                                    item.quantity = parseInt(quantityMatch[1] || quantityMatch[2]) || 1;
                                }
                            }
                            
                            // 分析商品信息
                            if (item.name) {
                                var analysis = analyzeProductInfo(item.name);
                                item.category = analysis.category;
                                item.brand = analysis.brand;
                                item.unit = analysis.unit;
                            }
                            
                            item.totalPrice = item.price * item.quantity;
                            
                            if (item.name.length > 0) {
                                order.items.push(item);
                            }
                        });
                        
                        // 如果没有提取到商品，尝试其他方法
                        if (order.items.length === 0) {
                            var fallbackItems = extractItemsFromOrderText(orderEl.textContent);
                            order.items = fallbackItems;
                        }
                        
                        if (order.orderNumber && order.items.length > 0) {
                            orders.push(order);
                        }
                        
                    } catch (error) {
                        console.error('处理订单时出错:', error);
                    }
                });
                
                console.log('成功提取订单数量:', orders.length);
                
                if (orders.length > 0) {
                    return orders.length === 1 ? orders[0] : orders;
                } else {
                    // 如果没有提取到订单，返回页面内容分析结果
                    return extractFromPageContent();
                }
                
            } catch (error) {
                console.error('提取过程中发生错误:', error.toString());
                return {
                    platform: 'pdd',
                    extractedDate: new Date().toISOString(),
                    error: error.toString(),
                    items: []
                };
            }
            
            // 从页面内容提取的辅助函数
            function extractFromPageContent() {
                console.log('使用页面内容分析...');
                var pageContent = document.body.innerText || document.body.textContent || '';
                var pageTitle = document.title || '';
                var pageURL = window.location.href;
                
                var items = [];
                var lines = pageContent.split('\\n');
                
                // 首先尝试找到订单日期
                var orderDate = '';
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    var dateMatch = line.match(/(20\\d{2}[-\\/年]\\d{1,2}[-\\/月]\\d{1,2}[日号]?)/);
                    if (dateMatch) {
                        orderDate = dateMatch[1].replace(/[年月]/g, '-').replace(/[日号]/g, '');
                        break;
                    }
                }
                
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (line.length < 3 || line.length > 200) continue;
                    if (line.match(/订单|物流|地址|手机|收货人|合计|总价|优惠|运费|支付/)) continue;
                    
                    var priceMatch = line.match(/(\\d+(?:\\.\\d+)?)/);
                    var price = priceMatch ? parseFloat(priceMatch[1]) : 0;
                    var quantityMatch = line.match(/x\\s*(\\d+)|\\s*(\\d+)\\s*[个个件份包]/);
                    var quantity = quantityMatch ? parseInt(quantityMatch[1] || quantityMatch[2]) : 1;
                    
                    var cleanName = line
                        .replace(/￥|¥|\\$/g, '')
                        .replace(/\\d+\\.?\\d*/g, '')
                        .replace(/x\\s*\\d+/g, '')
                        .replace(/\\s*\\d+\\s*[个个件份包]/g, '')
                        .trim();
                    
                    if (cleanName.length < 2) {
                        cleanName = line.length > 30 ? line.substring(0, 30) + '...' : line;
                    }
                    
                    if (cleanName.length > 1) {
                        var analysis = analyzeProductInfo(cleanName);
                        
                        items.push({
                            id: 'item_' + Date.now() + '_' + i,
                            name: cleanName,
                            quantity: quantity,
                            price: price,
                            totalPrice: price * quantity,
                            skuId: '',
                            imageUrl: '',
                            category: analysis.category,
                            brand: analysis.brand,
                            unit: analysis.unit
                        });
                        
                        if (items.length >= 10) break;
                    }
                }
                
                return {
                    platform: 'pdd',
                    orderDate: orderDate,
                    extractedDate: new Date().toISOString(),
                    pageURL: pageURL,
                    pageTitle: pageTitle,
                    items: items
                };
            }
            
            // 从订单文本中提取商品信息
            function extractItemsFromOrderText(orderText) {
                var items = [];
                var lines = orderText.split('\\n');
                
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (line.length < 2 || line.length > 100) continue;
                    
                    var priceMatch = line.match(/(\\d+(?:\\.\\d+)?)/);
                    var price = priceMatch ? parseFloat(priceMatch[1]) : 0;
                    var quantityMatch = line.match(/x\\s*(\\d+)|\\s*(\\d+)\\s*[个个件份包]/);
                    var quantity = quantityMatch ? parseInt(quantityMatch[1] || quantityMatch[2]) : 1;
                    
                    var cleanName = line
                        .replace(/￥|¥|\\$/g, '')
                        .replace(/\\d+\\.?\\d*/g, '')
                        .replace(/x\\s*\\d+/g, '')
                        .replace(/\\s*\\d+\\s*[个个件份包]/g, '')
                        .trim();
                    
                    if (cleanName.length > 1) {
                        var analysis = analyzeProductInfo(cleanName);
                        
                        items.push({
                            id: 'item_' + Date.now() + '_' + i,
                            name: cleanName,
                            quantity: quantity,
                            price: price,
                            totalPrice: price * quantity,
                            skuId: '',
                            imageUrl: '',
                            category: analysis.category,
                            brand: analysis.brand,
                            unit: analysis.unit
                        });
                    }
                }
                
                return items;
            }
            
            // 分析商品信息
            function analyzeProductInfo(name) {
                var category = '其他';
                var brand = '';
                var unit = '个';
                
                // 分类判断
                if (name.includes('水果') || name.includes('苹果') || name.includes('香蕉') || name.includes('橙子') || name.includes('葡萄') || name.includes('草莓')) {
                    category = '水果';
                } else if (name.includes('蔬菜') || name.includes('白菜') || name.includes('萝卜') || name.includes('西红柿') || name.includes('黄瓜') || name.includes('土豆')) {
                    category = '蔬菜';
                } else if (name.includes('衣服') || name.includes('裤子') || name.includes('鞋子') || name.includes('上衣') || name.includes('连衣裙') || name.includes('衬衫')) {
                    category = '服装';
                } else if (name.includes('手机') || name.includes('电脑') || name.includes('耳机') || name.includes('充电器') || name.includes('数据线') || name.includes('电子产品')) {
                    category = '电子产品';
                } else if (name.includes('零食') || name.includes('饼干') || name.includes('糖果') || name.includes('巧克力') || name.includes('坚果')) {
                    category = '零食';
                } else if (name.includes('饮料') || name.includes('水') || name.includes('茶') || name.includes('咖啡') || name.includes('果汁')) {
                    category = '饮料';
                } else if (name.includes('化妆品') || name.includes('面膜') || name.includes('口红') || name.includes('护肤品')) {
                    category = '化妆品';
                } else if (name.includes('图书') || name.includes('书') || name.includes('杂志') || name.includes('教材')) {
                    category = '图书';
                }
                
                // 品牌判断
                if (name.includes('苹果') && (name.includes('手机') || name.includes('电脑') || name.includes('平板'))) {
                    brand = '苹果';
                } else if (name.includes('华为') || name.includes('HUAWEI')) {
                    brand = '华为';
                } else if (name.includes('小米') || name.includes('MI')) {
                    brand = '小米';
                } else if (name.includes('OPPO')) {
                    brand = 'OPPO';
                } else if (name.includes('vivo') || name.includes('VIVO')) {
                    brand = 'vivo';
                } else if (name.includes('耐克') || name.includes('NIKE')) {
                    brand = '耐克';
                } else if (name.includes('阿迪达斯') || name.includes('ADIDAS')) {
                    brand = '阿迪达斯';
                }
                
                // 单位判断
                if (name.includes('斤') || name.includes('公斤')) {
                    unit = '斤';
                } else if (name.includes('克')) {
                    unit = '克';
                } else if (name.includes('升') || name.includes('毫升')) {
                    unit = name.includes('升') ? '升' : '毫升';
                } else if (name.includes('包')) {
                    unit = '包';
                } else if (name.includes('袋')) {
                    unit = '袋';
                } else if (name.includes('瓶')) {
                    unit = '瓶';
                } else if (name.includes('盒')) {
                    unit = '盒';
                } else if (name.includes('箱')) {
                    unit = '箱';
                }
                
                return {
                    category: category,
                    brand: brand,
                    unit: unit
                };
            }
        })();
        """
    }
    
    private func getSuningExtractionScript() -> String {
        return getTaobaoExtractionScript(); // 暂时使用淘宝的脚本作为模板
    }
    
    private func getKaolaExtractionScript() -> String {
        return getTaobaoExtractionScript(); // 暂时使用淘宝的脚本作为模板
    }
}