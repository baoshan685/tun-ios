//
//  PlatformDetector.swift
//  Order Import Technical Verification
//
//  Created by Assistant on 2025-09-18.
//

import Foundation

// MARK: - Platform Detection Result
struct PlatformDetectionResult {
    let platform: PlatformType
    let confidence: Double
    let detectedElements: [String]
    let isOrderPage: Bool
    let pageType: PageType
}

enum PageType: String {
    case orderList = "order_list"
    case orderDetail = "order_detail"
    case product = "product"
    case login = "login"
    case unknown = "unknown"
}

// MARK: - Platform Detector
class PlatformDetector {
    
    // MARK: - Detection Patterns
    private let platformPatterns: [PlatformType: PlatformPattern] = [
        .taobao: PlatformPattern(
            urlPatterns: [
                "taobao\\.com",
                "buyer\\.taobao\\.com",
                "trade\\.taobao\\.com",
                "main\\.m\\.taobao\\.com",
                "main\\.m\\.taobao\\.com/olist/index\\.html",
                "m\\.taobao\\.com"
            ],
            pageElements: [
                "order-list": [".order-item", ".trade-order", ".order-list"],
                "order-detail": [".order-detail", ".trade-detail", ".order-info"],
                "product": [".item", ".product", ".goods"],
                "login": [".login", ".signin", ".auth"]
            ],
            indicators: [
                "淘宝", "天猫", "Tmall", "Taobao"
            ]
        ),
        .tmall: PlatformPattern(
            urlPatterns: [
                "tmall\\.com",
                "order\\.tmall\\.com",
                "buyer\\.tmall\\.com"
            ],
            pageElements: [
                "order-list": [".order-item", ".trade-order"],
                "order-detail": [".order-detail", ".order-info"],
                "product": [".item", ".product"],
                "login": [".login", ".auth"]
            ],
            indicators: [
                "天猫", "Tmall", "tmall"
            ]
        ),
        .jd: PlatformPattern(
            urlPatterns: [
                "jd\\.com",
                "order\\.jd\\.com",
                "cart\\.jd\\.com",
                "trade\\.m\\.jd\\.com",
                "trade\\.m\\.jd\\.com/order/orderlist_jdm\\.shtml"
            ],
            pageElements: [
                "order-list": [".order-item", ".order-list-item"],
                "order-detail": [".order-detail", ".order-info"],
                "product": [".product-item", ".goods-item"],
                "login": [".login", ".signin"]
            ],
            indicators: [
                "京东", "JD", "jd.com"
            ]
        ),
        .pdd: PlatformPattern(
            urlPatterns: [
                "pinduoduo\\.com",
                "yangkeduo\\.com",
                "mobile\\.pinduoduo\\.com",
                "mobile\\.pinduoduo\\.com/orders\\.html",
                "mobile\\.pinduoduo\\.com/order",
                "pdd\\.com",
                "item\\.pdd\\.com"
            ],
            pageElements: [
                "order-list": [".order-list-item", ".order-item"],
                "order-detail": [".order-detail", ".order-info"],
                "product": [".goods-item", ".product-item"],
                "login": [".login", ".signin"]
            ],
            indicators: [
                "拼多多", "PDD", "pinduoduo"
            ]
        ),
        .suning: PlatformPattern(
            urlPatterns: [
                "suning\\.com",
                "order\\.suning\\.com",
                "my\\.suning\\.com"
            ],
            pageElements: [
                "order-list": [".order-item", ".order-list"],
                "order-detail": [".order-detail", ".order-info"],
                "product": [".product-item", ".goods-item"],
                "login": [".login", ".signin"]
            ],
            indicators: [
                "苏宁", "苏宁易购", "suning"
            ]
        ),
        .kaola: PlatformPattern(
            urlPatterns: [
                "kaola\\.com",
                "order\\.kaola\\.com",
                "my\\.kaola\\.com"
            ],
            pageElements: [
                "order-list": [".order-item", ".order-list"],
                "order-detail": [".order-detail", ".order-info"],
                "product": [".product-item", ".goods-item"],
                "login": [".login", ".signin"]
            ],
            indicators: [
                "考拉", "考拉海购", "kaola"
            ]
        )
    ]
    
    // MARK: - Public Methods
    func detectPlatform(from url: URL, htmlContent: String? = nil) -> PlatformDetectionResult {
        let urlString = url.absoluteString.lowercased()
        
        var maxConfidence: Double = 0.0
        var detectedPlatform: PlatformType = .unknown
        var detectedElements: [String] = []
        var detectedIsOrderPage = false
        var pageType: PageType = .unknown
        
        // 遍历所有平台进行匹配
        for (platform, _) in platformPatterns {
            let confidence = calculateConfidence(for: platform, urlString: urlString, htmlContent: htmlContent)
            
            if confidence > maxConfidence {
                maxConfidence = confidence
                detectedPlatform = platform
                detectedElements = getDetectedElements(for: platform, htmlContent: htmlContent)
                
                // 判断是否为订单页面
                detectedIsOrderPage = isOrderPage(for: platform, detectedElements: detectedElements)
                pageType = determinePageType(for: platform, detectedElements: detectedElements)
            }
        }
        
        return PlatformDetectionResult(
            platform: detectedPlatform,
            confidence: maxConfidence,
            detectedElements: detectedElements,
            isOrderPage: detectedIsOrderPage,
            pageType: pageType
        )
    }
    
    func getLoginURL(for platform: PlatformType) -> URL? {
        switch platform {
        case .taobao:
            return URL(string: "https://login.taobao.com")
        case .tmall:
            return URL(string: "https://login.tmall.com")
        case .jd:
            return URL(string: "https://passport.jd.com")
        case .pdd:
            return URL(string: "https://mobile.pinduoduo.com")
        case .suning:
            return URL(string: "https://login.suning.com")
        case .kaola:
            return URL(string: "https://login.kaola.com")
        case .unknown:
            return nil
        }
    }
    
    func getOrderPageURL(for platform: PlatformType) -> URL? {
        switch platform {
        case .taobao:
            return URL(string: "https://buyer.taobao.com")
        case .tmall:
            return URL(string: "https://order.tmall.com")
        case .jd:
            return URL(string: "https://order.jd.com")
        case .pdd:
            return URL(string: "https://mobile.pinduoduo.com")
        case .suning:
            return URL(string: "https://order.suning.com")
        case .kaola:
            return URL(string: "https://order.kaola.com")
        case .unknown:
            return nil
        }
    }
    
    // MARK: - Private Methods
    private func calculateConfidence(for platform: PlatformType, urlString: String, htmlContent: String?) -> Double {
        guard let pattern = platformPatterns[platform] else { return 0.0 }
        
        var confidence: Double = 0.0
        
        // URL匹配 (权重 40%)
        for urlPattern in pattern.urlPatterns {
            if urlString.contains(urlPattern) {
                confidence += 0.4
                break
            }
        }
        
        // HTML内容匹配 (权重 60%)
        if let html = htmlContent {
            // 检查指示词
            for indicator in pattern.indicators {
                if html.lowercased().contains(indicator.lowercased()) {
                    confidence += 0.2
                }
            }
            
            // 检查页面元素
            for (_, elements) in pattern.pageElements {
                for element in elements {
                    if html.contains(element) {
                        confidence += 0.1
                    }
                }
            }
        }
        
        return min(confidence, 1.0)
    }
    
    private func getDetectedElements(for platform: PlatformType, htmlContent: String?) -> [String] {
        guard let pattern = platformPatterns[platform], let html = htmlContent else { return [] }
        
        var detectedElements: [String] = []
        
        for (_, elements) in pattern.pageElements {
            for element in elements {
                if html.contains(element) {
                    detectedElements.append(element)
                }
            }
        }
        
        return detectedElements
    }
    
    private func isOrderPage(for platform: PlatformType, detectedElements: [String]) -> Bool {
        guard let pattern = platformPatterns[platform] else { return false }
        
        let orderElements = (pattern.pageElements["order-list"] ?? []) + (pattern.pageElements["order-detail"] ?? [])
        
        for element in orderElements {
            if detectedElements.contains(element) {
                return true
            }
        }
        
        return false
    }
    
    private func determinePageType(for platform: PlatformType, detectedElements: [String]) -> PageType {
        guard let pattern = platformPatterns[platform] else { return .unknown }
        
        let orderListElements = pattern.pageElements["order-list"] ?? []
        let orderDetailElements = pattern.pageElements["order-detail"] ?? []
        let productElements = pattern.pageElements["product"] ?? []
        let loginElements = pattern.pageElements["login"] ?? []
        
        // 计算每种页面类型的匹配数量
        let orderListCount = orderListElements.filter { detectedElements.contains($0) }.count
        let orderDetailCount = orderDetailElements.filter { detectedElements.contains($0) }.count
        let productCount = productElements.filter { detectedElements.contains($0) }.count
        let loginCount = loginElements.filter { detectedElements.contains($0) }.count
        
        // 返回匹配数量最多的页面类型
        let maxCount = max(orderListCount, orderDetailCount, productCount, loginCount)
        
        if maxCount == 0 { return .unknown }
        
        if orderListCount == maxCount { return .orderList }
        if orderDetailCount == maxCount { return .orderDetail }
        if productCount == maxCount { return .product }
        if loginCount == maxCount { return .login }
        
        return .unknown
    }
}

// MARK: - Platform Pattern
struct PlatformPattern {
    let urlPatterns: [String]
    let pageElements: [String: [String]]
    let indicators: [String]
}