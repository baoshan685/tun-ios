//
//  AppConfig.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation

struct AppConfig {
    // MARK: - 应用信息
    static let appName = "Tun物品管理"
    static let appVersion = "1.0.0"
    static let buildNumber = "1"
    
    // MARK: - API 配置
    struct API {
        #if DEBUG
        static let baseURL = "http://211.159.179.141:3001"
        #elseif STAGING
        static let baseURL = "http://211.159.179.141:3001"
        #else
        static let baseURL = "https://t.3i0.cn"
        #endif
        
        static let timeout: TimeInterval = 30.0
        static let maxRetryCount = 3
        
        // API 端点
        struct Endpoints {
            // 认证相关
            static let login = "/auth/login"
            static let register = "/auth/register"
            static let logout = "/auth/logout"
            static let refreshToken = "/auth/refresh"
            static let getUserInfo = "/auth/me"
            static let getCaptcha = "/auth/captcha"
            static let forgotPassword = "/auth/forgot-password"
            static let resetPassword = "/auth/reset-password"
            
            // 用户相关
            static let userProfile = "/users/profile"
            static let updateProfile = "/users/profile"
            static let changePassword = "/users/password"
            static let deleteAccount = "/users/delete"
            static let uploadAvatar = "/users/avatar"
            
            // 物品管理
            static let items = "/items"
            static let itemDetail = "/items/{id}"
            static let createItem = "/items"
            static let updateItem = "/items/{id}"
            static let deleteItem = "/items/{id}"
            static let recordUsage = "/items/{id}/usage"
            static let getUsageHistory = "/items/{id}/usage"
            static let batchOperation = "/items/batch"
            static let statsOverview = "/items/stats/overview"
            
            // 位置管理
            static let locations = "/locations"
            static let createLocation = "/locations"
            static let updateLocation = "/locations/{id}"
            static let deleteLocation = "/locations/{id}"
            static let getSubLocations = "/locations/{id}/sublocations"
            static let createSubLocation = "/locations/{id}/sublocations"
            
            // 分类管理
            static let categories = "/categories"
            static let createCategory = "/categories"
            static let updateCategory = "/categories/{id}"
            static let deleteCategory = "/categories/{id}"
            
            // AI识别
            static let aiRecognition = "/api/ai/recognize"
            static let aiPhotoRecognition = "/api/ai/photo-recognize"
            static let aiPhysicalRecognition = "/api/ai/physical-recognize"
            static let aiMultiRecognition = "/api/ai/multi-recognize"
            static let aiServiceStatus = "/api/ai/status"
            static let aiProductRecognition = "/api/ai/product-recognition"
            static let aiTextRecognition = "/api/ai/text-recognition"
            static let aiBarcodeRecognition = "/api/ai/barcode-recognition"
            static let aiReceiptRecognition = "/api/ai/receipt-recognition"
            
            // 文件上传
            static let uploadImage = "/upload/image"
            static let uploadFile = "/upload/file"
            
            // 统计分析
            static let statistics = "/statistics"
            static let categoryStats = "/statistics/categories"
            static let expiryStats = "/statistics/expiry"
            static let consumptionStats = "/statistics/consumption"
            
            // 监控和健康检查
            static let healthCheck = "/health"
            static let monitoringOverview = "/monitoring/overview"
            static let userStats = "/users/stats"
            static let aiUsageStats = "/ai-usage/stats"
        }
    }
    
    // MARK: - 缓存配置
    struct Cache {
        static let memoryCapacity = 50 * 1024 * 1024 // 50MB
        static let diskCapacity = 100 * 1024 * 1024  // 100MB
        static let cacheDirectory = "tun_ios_cache"
        static let maxDataCacheCount = 1000
        static let maxImageCacheCount = 500
        static let maxImageCacheSize = 20 * 1024 * 1024 // 20MB
        static let maxDataCacheSize = 30 * 1024 * 1024 // 30MB
        
        // 缓存键
        struct Keys {
            static let userToken = "user_token"
            static let refreshToken = "refresh_token"
            static let userProfile = "user_profile"
            static let appSettings = "app_settings"
            static let notificationSettings = "notification_settings"
            static let lastSyncTime = "last_sync_time"
        }
    }
    
    // MARK: - 通知配置
    struct Notification {
        static let defaultReminderDays = 3
        static let maxReminderDays = 7
        static let minReminderDays = 1
        
        // 通知标识符
        struct Identifiers {
            static let expiryReminder = "EXPIRED_ITEM"
            static let lowStockReminder = "LOW_STOCK"
            static let generalReminder = "GENERAL_REMINDER"
        }
    }
    
    // MARK: - UI 配置
    struct UI {
        static let cornerRadius: CGFloat = 12.0
        static let shadowRadius: CGFloat = 4.0
        static let animationDuration: Double = 0.3
        static let hapticFeedbackEnabled = true
        
        // 颜色主题
        struct Colors {
            static let primaryColor = "AccentColor"
            static let secondaryColor = "SecondaryColor"
            static let backgroundColor = "BackgroundColor"
            static let surfaceColor = "SurfaceColor"
            static let errorColor = "ErrorColor"
            static let warningColor = "WarningColor"
            static let successColor = "SuccessColor"
        }
        
        // 字体大小
        struct FontSizes {
            static let largeTitle: CGFloat = 34
            static let title1: CGFloat = 28
            static let title2: CGFloat = 22
            static let title3: CGFloat = 20
            static let headline: CGFloat = 17
            static let body: CGFloat = 17
            static let callout: CGFloat = 16
            static let subheadline: CGFloat = 15
            static let footnote: CGFloat = 13
            static let caption1: CGFloat = 12
            static let caption2: CGFloat = 11
        }
    }
    
    // MARK: - 数据限制
    struct Limits {
        static let maxItemNameLength = 100
        static let maxDescriptionLength = 500
        static let maxLocationNameLength = 50
        static let maxCategoryNameLength = 30
        static let maxImageSize = 10 * 1024 * 1024 // 10MB
        static let maxImagesPerItem = 5
        static let maxItemsPerPage = 20
        static let maxSearchResults = 100
    }
    
    // MARK: - 功能开关
    struct Features {
        static let aiRecognitionEnabled = true
        static let barcodeRecognitionEnabled = true
        static let receiptRecognitionEnabled = true
        static let locationTrackingEnabled = false
        static let analyticsEnabled = false
        static let crashReportingEnabled = true
        static let debugModeEnabled = false
        
        #if DEBUG
        static let loggingEnabled = true
        #else
        static let loggingEnabled = false
        #endif
    }
    
    // MARK: - 第三方服务配置
    struct ThirdParty {
        // AI 服务配置
        struct AI {
            static let provider = "doubao" // 豆包AI
            static let maxImageSize = 4 * 1024 * 1024 // 4MB
            static let supportedFormats = ["jpg", "jpeg", "png", "webp"]
            static let timeout: TimeInterval = 60.0
        }
        
        // 分析服务
        struct Analytics {
            static let enabled = false
            static let apiKey = ""
        }
        
        // 崩溃报告
        struct CrashReporting {
            static let enabled = true
            static let apiKey = ""
        }
    }
    
    // MARK: - 开发配置
    struct Development {
        #if DEBUG
        static let isDebugMode = true
        static let showDebugInfo = true
        static let mockDataEnabled = false
        #else
        static let isDebugMode = false
        static let showDebugInfo = false
        static let mockDataEnabled = false
        #endif
        
        static let logLevel: LogLevel = isDebugMode ? .debug : .error
    }
    
    // MARK: - 安全配置
    struct Security {
        static let tokenExpirationTime: TimeInterval = 24 * 60 * 60 // 24小时
        static let refreshTokenExpirationTime: TimeInterval = 7 * 24 * 60 * 60 // 7天
        static let maxLoginAttempts = 5
        static let lockoutDuration: TimeInterval = 15 * 60 // 15分钟
        static let passwordMinLength = 6
        static let passwordMaxLength = 128
    }
    
    // MARK: - 本地化配置
    struct Localization {
        static let defaultLanguage = "zh-Hans"
        static let supportedLanguages = ["zh-Hans", "en"]
        static let dateFormat = "yyyy-MM-dd"
        static let timeFormat = "HH:mm"
        static let dateTimeFormat = "yyyy-MM-dd HH:mm"
    }
}

// MARK: - 日志级别
enum LogLevel: String, CaseIterable {
    case debug = "DEBUG"
    case info = "INFO"
    case warning = "WARNING"
    case error = "ERROR"
    case critical = "CRITICAL"
    
    var priority: Int {
        switch self {
        case .debug: return 0
        case .info: return 1
        case .warning: return 2
        case .error: return 3
        case .critical: return 4
        }
    }
}

// MARK: - 环境配置
enum AppEnvironment {
    case development
    case staging
    case production
    
    static var current: AppEnvironment {
        #if DEBUG
        return .development
        #elseif STAGING
        return .staging
        #else
        return .production
        #endif
    }
    
    var apiBaseURL: String {
        switch self {
        case .development:
            return "http://211.159.179.141:3001"
        case .staging:
            return "http://211.159.179.141:3001"
        case .production:
            return "https://t.3i0.cn"
        }
    }
    
    var name: String {
        switch self {
        case .development: return "开发环境"
        case .staging: return "测试环境"
        case .production: return "生产环境"
        }
    }
}

// MARK: - 扩展：便捷方法
extension AppConfig {
    static var currentEnvironment: AppEnvironment {
        return AppEnvironment.current
    }
    
    static var isDebugBuild: Bool {
        return Development.isDebugMode
    }
    
    static var appDisplayName: String {
        return Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? appName
    }
    
    static var bundleIdentifier: String {
        return Bundle.main.bundleIdentifier ?? "com.tun.ios"
    }
    
    static var currentVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? appVersion
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? buildNumber
        return "\(version) (\(build))"
    }
}