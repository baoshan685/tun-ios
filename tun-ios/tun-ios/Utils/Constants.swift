//
//  Constants.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import SwiftUI

// MARK: - 字符串常量
struct Strings {
    // MARK: - 通用
    struct Common {
        static let ok = "确定"
        static let cancel = "取消"
        static let save = "保存"
        static let delete = "删除"
        static let edit = "编辑"
        static let add = "添加"
        static let search = "搜索"
        static let filter = "筛选"
        static let sort = "排序"
        static let refresh = "刷新"
        static let loading = "加载中..."
        static let retry = "重试"
        static let done = "完成"
        static let next = "下一步"
        static let previous = "上一步"
        static let close = "关闭"
        static let back = "返回"
        static let submit = "提交"
        static let confirm = "确认"
        static let yes = "是"
        static let no = "否"
        static let enable = "启用"
        static let disable = "禁用"
        static let on = "开启"
        static let off = "关闭"
        static let all = "全部"
        static let none = "无"
        static let other = "其他"
        static let unknown = "未知"
        static let optional = "可选"
        static let required = "必填"
    }
    
    // MARK: - 标签栏
    struct TabBar {
        static let items = "物品"
        static let ai = "AI识别"
        static let statistics = "统计"
        static let settings = "设置"
    }
    
    // MARK: - 认证
    struct Auth {
        static let login = "登录"
        static let register = "注册"
        static let logout = "退出登录"
        static let email = "邮箱"
        static let password = "密码"
        static let confirmPassword = "确认密码"
        static let forgotPassword = "忘记密码？"
        static let resetPassword = "重置密码"
        static let loginTitle = "欢迎回来"
        static let loginSubtitle = "登录您的账户以继续"
        static let registerTitle = "创建账户"
        static let registerSubtitle = "注册新账户开始使用"
        static let emailPlaceholder = "请输入邮箱地址"
        static let passwordPlaceholder = "请输入密码"
        static let confirmPasswordPlaceholder = "请再次输入密码"
        static let loginButton = "登录"
        static let registerButton = "注册"
        static let noAccount = "还没有账户？"
        static let hasAccount = "已有账户？"
        static let signUp = "立即注册"
        static let signIn = "立即登录"
    }
    
    // MARK: - 物品管理
    struct Items {
        static let title = "我的物品"
        static let addItem = "添加物品"
        static let editItem = "编辑物品"
        static let itemDetail = "物品详情"
        static let itemName = "物品名称"
        static let itemDescription = "物品描述"
        static let category = "分类"
        static let location = "位置"
        static let subLocation = "子位置"
        static let quantity = "数量"
        static let unit = "单位"
        static let purchaseDate = "购买日期"
        static let expiryDate = "过期日期"
        static let price = "价格"
        static let brand = "品牌"
        static let model = "型号"
        static let barcode = "条形码"
        static let notes = "备注"
        static let photos = "照片"
        static let status = "状态"
        static let consume = "消耗"
        static let consumeQuantity = "消耗数量"
        static let consumeDate = "消耗日期"
        static let consumeReason = "消耗原因"
        static let deleteConfirm = "确定要删除这个物品吗？"
        static let deleteSuccess = "物品删除成功"
        static let saveSuccess = "物品保存成功"
        static let consumeSuccess = "物品消耗记录成功"
        static let emptyState = "暂无物品"
        static let emptyStateDescription = "点击右上角 + 号添加您的第一个物品"
        static let searchPlaceholder = "搜索物品名称、分类或位置"
        static let filterByCategory = "按分类筛选"
        static let filterByLocation = "按位置筛选"
        static let filterByStatus = "按状态筛选"
        static let sortByName = "按名称排序"
        static let sortByDate = "按日期排序"
        static let sortByExpiry = "按过期时间排序"
        static let sortByQuantity = "按数量排序"
    }
    
    // MARK: - 物品状态
    struct ItemStatus {
        static let normal = "正常"
        static let lowStock = "库存不足"
        static let nearExpiry = "即将过期"
        static let expired = "已过期"
        static let consumed = "已消耗"
    }
    
    // MARK: - AI识别
    struct AI {
        static let title = "AI识别"
        static let productRecognition = "商品识别"
        static let textRecognition = "文字识别"
        static let barcodeRecognition = "条码识别"
        static let receiptRecognition = "小票识别"
        static let batchProcessing = "批量处理"
        static let recognitionHistory = "识别历史"
        static let aiSettings = "AI设置"
        static let takePhoto = "拍照"
        static let selectPhoto = "选择照片"
        static let recognizing = "识别中..."
        static let recognitionSuccess = "识别成功"
        static let recognitionFailed = "识别失败"
        static let noResultsFound = "未识别到相关信息"
        static let retryRecognition = "重新识别"
        static let saveToItems = "保存到物品"
        static let recognitionResult = "识别结果"
        static let confidence = "置信度"
        static let processingImage = "处理图片中..."
        static let uploadingImage = "上传图片中..."
    }
    
    // MARK: - 位置管理
    struct Locations {
        static let title = "位置管理"
        static let addLocation = "添加位置"
        static let editLocation = "编辑位置"
        static let locationName = "位置名称"
        static let addSubLocation = "添加子位置"
        static let subLocationName = "子位置名称"
        static let selectLocation = "选择位置"
        static let selectSubLocation = "选择子位置"
        static let deleteLocationConfirm = "确定要删除这个位置吗？"
        static let deleteSubLocationConfirm = "确定要删除这个子位置吗？"
        static let locationInUse = "该位置正在被使用，无法删除"
        static let noLocations = "暂无位置"
        static let noSubLocations = "暂无子位置"
    }
    
    // MARK: - 分类管理
    struct Categories {
        static let title = "分类管理"
        static let addCategory = "添加分类"
        static let editCategory = "编辑分类"
        static let categoryName = "分类名称"
        static let selectCategory = "选择分类"
        static let deleteCategoryConfirm = "确定要删除这个分类吗？"
        static let categoryInUse = "该分类正在被使用，无法删除"
        static let noCategories = "暂无分类"
    }
    
    // MARK: - 统计分析
    struct Statistics {
        static let title = "统计分析"
        static let overview = "概览"
        static let totalItems = "物品总数"
        static let totalValue = "总价值"
        static let expiringItems = "即将过期"
        static let lowStockItems = "库存不足"
        static let categoryDistribution = "分类分布"
        static let locationDistribution = "位置分布"
        static let expiryTrend = "过期趋势"
        static let consumptionRate = "消耗率"
        static let stockWarning = "库存预警"
        static let timeRange = "时间范围"
        static let lastWeek = "最近一周"
        static let lastMonth = "最近一月"
        static let lastThreeMonths = "最近三月"
        static let lastYear = "最近一年"
        static let allTime = "全部时间"
        static let noData = "暂无数据"
        static let items = "件"
        static let yuan = "元"
    }
    
    // MARK: - 设置
    struct Settings {
        static let title = "设置"
        static let userProfile = "用户信息"
        static let notifications = "通知设置"
        static let appSettings = "应用设置"
        static let dataManagement = "数据管理"
        static let about = "关于应用"
        static let account = "账户"
        static let privacy = "隐私"
        static let security = "安全"
        static let language = "语言"
        static let theme = "主题"
        static let cache = "缓存"
        static let backup = "备份"
        static let restore = "恢复"
        static let export = "导出"
        static let importData = "导入"
        static let clearCache = "清除缓存"
        static let clearCacheConfirm = "确定要清除缓存吗？"
        static let clearCacheSuccess = "缓存清除成功"
        static let version = "版本"
        static let buildNumber = "构建号"
        static let developer = "开发者"
        static let contact = "联系我们"
        static let feedback = "意见反馈"
        static let rateApp = "评价应用"
        static let shareApp = "分享应用"
        static let termsOfService = "服务条款"
        static let privacyPolicy = "隐私政策"
        static let openSourceLicenses = "开源许可"
    }
    
    // MARK: - 通知设置
    struct NotificationSettings {
        static let title = "通知设置"
        static let enableNotifications = "启用通知"
        static let expiryReminders = "过期提醒"
        static let lowStockReminders = "库存不足提醒"
        static let reminderTime = "提醒时间"
        static let reminderDays = "提前天数"
        static let testNotification = "测试通知"
        static let notificationPermissionDenied = "通知权限被拒绝"
        static let notificationPermissionDeniedMessage = "请在设置中开启通知权限以接收提醒"
        static let goToSettings = "前往设置"
    }
    
    // MARK: - 错误信息
    struct Errors {
        static let networkError = "网络连接失败"
        static let serverError = "服务器错误"
        static let unknownError = "未知错误"
        static let invalidInput = "输入无效"
        static let authenticationFailed = "认证失败"
        static let permissionDenied = "权限被拒绝"
        static let fileNotFound = "文件未找到"
        static let imageTooLarge = "图片文件过大"
        static let unsupportedFormat = "不支持的文件格式"
        static let operationFailed = "操作失败"
        static let dataCorrupted = "数据损坏"
        static let storageError = "存储错误"
        static let cameraNotAvailable = "相机不可用"
        static let photoLibraryNotAvailable = "照片库不可用"
    }
    
    // MARK: - 验证信息
    struct Validation {
        static let emailRequired = "请输入邮箱地址"
        static let emailInvalid = "邮箱格式不正确"
        static let passwordRequired = "请输入密码"
        static let passwordTooShort = "密码长度至少6位"
        static let passwordMismatch = "两次输入的密码不一致"
        static let nameRequired = "请输入名称"
        static let nameTooLong = "名称长度不能超过{max}个字符"
        static let quantityRequired = "请输入数量"
        static let quantityInvalid = "数量必须大于0"
        static let priceInvalid = "价格格式不正确"
        static let dateInvalid = "日期格式不正确"
        static let categoryRequired = "请选择分类"
        static let locationRequired = "请选择位置"
    }
}

// MARK: - 图标常量
struct Icons {
    // MARK: - 系统图标
    struct System {
        static let add = "plus"
        static let edit = "pencil"
        static let delete = "trash"
        static let search = "magnifyingglass"
        static let filter = "line.3.horizontal.decrease.circle"
        static let sort = "arrow.up.arrow.down"
        static let refresh = "arrow.clockwise"
        static let settings = "gearshape"
        static let user = "person"
        static let camera = "camera"
        static let photo = "photo"
        static let location = "location"
        static let calendar = "calendar"
        static let clock = "clock"
        static let bell = "bell"
        static let heart = "heart"
        static let star = "star"
        static let bookmark = "bookmark"
        static let share = "square.and.arrow.up"
        static let info = "info.circle"
        static let warning = "exclamationmark.triangle"
        static let error = "xmark.circle"
        static let success = "checkmark.circle"
        static let close = "xmark"
        static let back = "chevron.left"
        static let forward = "chevron.right"
        static let up = "chevron.up"
        static let down = "chevron.down"
        static let home = "house"
        static let list = "list.bullet"
        static let grid = "square.grid.2x2"
        static let chart = "chart.bar"
        static let eye = "eye"
        static let eyeSlash = "eye.slash"
        static let lock = "lock"
        static let unlock = "lock.open"
        static let mail = "envelope"
        static let phone = "phone"
        static let globe = "globe"
        static let wifi = "wifi"
        static let bluetooth = "bluetooth"
        static let battery = "battery.100"
    }
    
    // MARK: - 标签栏图标
    struct TabBar {
        static let items = "archivebox"
        static let itemsFilled = "archivebox.fill"
        static let ai = "brain.head.profile"
        static let aiFilled = "brain.head.profile.fill"
        static let statistics = "chart.bar.xaxis"
        static let statisticsFilled = "chart.bar.xaxis.fill"
        static let settings = "gearshape"
        static let settingsFilled = "gearshape.fill"
    }
    
    // MARK: - 物品相关图标
    struct Items {
        static let item = "archivebox"
        static let category = "folder"
        static let location = "location"
        static let quantity = "number"
        static let price = "dollarsign.circle"
        static let expiry = "calendar.badge.exclamationmark"
        static let barcode = "barcode"
        static let consume = "minus.circle"
        static let lowStock = "exclamationmark.triangle"
        static let expired = "xmark.circle"
        static let nearExpiry = "clock.badge.exclamationmark"
    }
    
    // MARK: - AI相关图标
    struct AI {
        static let recognition = "brain.head.profile"
        static let camera = "camera.viewfinder"
        static let photo = "photo.on.rectangle"
        static let barcode = "barcode.viewfinder"
        static let text = "text.viewfinder"
        static let receipt = "receipt"
        static let batch = "square.stack.3d.up"
        static let history = "clock.arrow.circlepath"
        static let processing = "gear.badge"
    }
}

// MARK: - 颜色常量
struct ColorNames {
    static let primary = "PrimaryColor"
    static let secondary = "SecondaryColor"
    static let accent = "AccentColor"
    static let background = "BackgroundColor"
    static let surface = "SurfaceColor"
    static let error = "ErrorColor"
    static let warning = "WarningColor"
    static let success = "SuccessColor"
    static let info = "InfoColor"
    static let text = "TextColor"
    static let textSecondary = "TextSecondaryColor"
    static let border = "BorderColor"
    static let separator = "SeparatorColor"
    static let shadow = "ShadowColor"
}

// MARK: - 动画常量
struct Animations {
    static let defaultDuration: Double = 0.3
    static let fastDuration: Double = 0.15
    static let slowDuration: Double = 0.5
    static let springDamping: Double = 0.8
    static let springResponse: Double = 0.4
}

// MARK: - 布局常量
struct Layout {
    static let padding: CGFloat = 16
    static let smallPadding: CGFloat = 8
    static let largePadding: CGFloat = 24
    static let cornerRadius: CGFloat = 12
    static let smallCornerRadius: CGFloat = 8
    static let largeCornerRadius: CGFloat = 16
    static let borderWidth: CGFloat = 1
    static let shadowRadius: CGFloat = 4
    static let shadowOpacity: Double = 0.1
    static let shadowOffset: CGSize = CGSize(width: 0, height: 2)
    static let minTouchTarget: CGFloat = 44
    static let maxContentWidth: CGFloat = 600
}

// MARK: - 时间常量
struct TimeConstants {
    static let secondsInMinute = 60
    static let minutesInHour = 60
    static let hoursInDay = 24
    static let daysInWeek = 7
    static let daysInMonth = 30
    static let daysInYear = 365
    
    static let millisecondsInSecond = 1000
    static let microsecondsInSecond = 1_000_000
    static let nanosecondsInSecond = 1_000_000_000
}

// MARK: - 数据格式常量
struct DataFormats {
    static let dateFormat = "yyyy-MM-dd"
    static let timeFormat = "HH:mm"
    static let dateTimeFormat = "yyyy-MM-dd HH:mm"
    static let isoDateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
    static let displayDateFormat = "MM月dd日"
    static let displayTimeFormat = "HH:mm"
    static let displayDateTimeFormat = "MM月dd日 HH:mm"
    
    static let currencyFormat = "¥%.2f"
    static let percentageFormat = "%.1f%%"
    static let numberFormat = "%.0f"
    static let decimalFormat = "%.2f"
}

// MARK: - 正则表达式常量
struct RegexPatterns {
    static let email = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
    static let phone = "^1[3-9]\\d{9}$"
    static let password = "^.{6,}$"
    static let barcode = "^\\d{8,14}$"
    static let price = "^\\d+(\\.\\d{1,2})?$"
    static let quantity = "^[1-9]\\d*$"
}

// MARK: - 文件类型常量
struct FileTypes {
    static let supportedImageTypes = ["jpg", "jpeg", "png", "heic", "webp"]
    static let supportedDocumentTypes = ["pdf", "doc", "docx", "txt"]
    static let maxImageSize = 10 * 1024 * 1024 // 10MB
    static let maxDocumentSize = 50 * 1024 * 1024 // 50MB
}

// MARK: - 网络常量
struct NetworkConstants {
    static let timeoutInterval: TimeInterval = 30
    static let maxRetryCount = 3
    static let retryDelay: TimeInterval = 1
    static let maxConcurrentOperations = 5
    static let cachePolicy: URLRequest.CachePolicy = .useProtocolCachePolicy
}

// MARK: - 用户默认值键
struct UserDefaultsKeys {
    static let isFirstLaunch = "isFirstLaunch"
    static let hasSeenOnboarding = "hasSeenOnboarding"
    static let userToken = "userToken"
    static let refreshToken = "refreshToken"
    static let userProfile = "userProfile"
    static let appSettings = "appSettings"
    static let notificationSettings = "notificationSettings"
    static let lastSyncTime = "lastSyncTime"
    static let selectedLanguage = "selectedLanguage"
    static let selectedTheme = "selectedTheme"
    static let cacheSize = "cacheSize"
    static let lastBackupTime = "lastBackupTime"
}

// MARK: - 通知名称
struct NotificationNames {
    static let userDidLogin = "UserDidLogin"
    static let userDidLogout = "UserDidLogout"
    static let userProfileDidUpdate = "UserProfileDidUpdate"
    static let itemDidCreate = "ItemDidCreate"
    static let itemDidUpdate = "ItemDidUpdate"
    static let itemDidDelete = "ItemDidDelete"
    static let itemDidConsume = "ItemDidConsume"
    static let locationDidCreate = "LocationDidCreate"
    static let locationDidUpdate = "LocationDidUpdate"
    static let locationDidDelete = "LocationDidDelete"
    static let categoryDidCreate = "CategoryDidCreate"
    static let categoryDidUpdate = "CategoryDidUpdate"
    static let categoryDidDelete = "CategoryDidDelete"
    static let networkStatusDidChange = "NetworkStatusDidChange"
    static let appDidBecomeActive = "AppDidBecomeActive"
    static let appDidEnterBackground = "AppDidEnterBackground"
}