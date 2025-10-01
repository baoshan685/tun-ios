//
//  Extensions.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import SwiftUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

// MARK: - String Extensions
extension String {
    /// 验证邮箱格式
    var isValidEmail: Bool {
        let emailRegex = RegexPatterns.email
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
    
    /// 验证手机号格式
    var isValidPhone: Bool {
        let phoneRegex = RegexPatterns.phone
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self)
    }
    
    /// 验证密码格式
    var isValidPassword: Bool {
        return self.count >= AppConfig.Security.passwordMinLength && 
               self.count <= AppConfig.Security.passwordMaxLength
    }
    
    /// 验证条形码格式
    var isValidBarcode: Bool {
        let barcodeRegex = RegexPatterns.barcode
        let barcodePredicate = NSPredicate(format: "SELF MATCHES %@", barcodeRegex)
        return barcodePredicate.evaluate(with: self)
    }
    
    /// 移除首尾空白字符
    var trimmed: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// 检查是否为空或只包含空白字符
    var isBlank: Bool {
        return self.trimmed.isEmpty
    }
    
    /// 限制字符串长度
    func truncated(to length: Int, trailing: String = "...") -> String {
        if self.count <= length {
            return self
        }
        return String(self.prefix(length)) + trailing
    }
    
    /// 本地化字符串
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    /// 格式化价格字符串
    var formattedPrice: String {
        if let price = Double(self) {
            return String(format: DataFormats.currencyFormat, price)
        }
        return self
    }
    
    /// 生成UUID
    static func generateUUID() -> String {
        return UUID().uuidString
    }
    
    /// 安全的子字符串
    func safeSubstring(from index: Int, length: Int) -> String {
        let startIndex = self.index(self.startIndex, offsetBy: max(0, index))
        let endIndex = self.index(startIndex, offsetBy: min(length, self.count - index))
        return String(self[startIndex..<endIndex])
    }
}

// MARK: - Date Extensions
extension Date {
    /// 格式化为显示日期
    var displayDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = DataFormats.displayDateFormat
        formatter.locale = Locale(identifier: AppConfig.Localization.defaultLanguage)
        return formatter.string(from: self)
    }
    
    /// 格式化为显示时间
    var displayTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = DataFormats.displayTimeFormat
        formatter.locale = Locale(identifier: AppConfig.Localization.defaultLanguage)
        return formatter.string(from: self)
    }
    
    /// 格式化为显示日期时间
    var displayDateTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = DataFormats.displayDateTimeFormat
        formatter.locale = Locale(identifier: AppConfig.Localization.defaultLanguage)
        return formatter.string(from: self)
    }
    
    /// 格式化为ISO日期字符串
    var isoString: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: self)
    }
    
    /// 从ISO字符串创建日期
    static func fromISOString(_ string: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: string)
    }
    
    /// 检查是否是今天
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    /// 检查是否是昨天
    var isYesterday: Bool {
        return Calendar.current.isDateInYesterday(self)
    }
    
    /// 检查是否是明天
    var isTomorrow: Bool {
        return Calendar.current.isDateInTomorrow(self)
    }
    
    /// 检查是否是本周
    var isThisWeek: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    /// 检查是否是本月
    var isThisMonth: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }
    
    /// 检查是否是本年
    var isThisYear: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .year)
    }
    
    /// 距离现在的天数
    var daysFromNow: Int {
        return Calendar.current.dateComponents([.day], from: Date(), to: self).day ?? 0
    }
    
    /// 距离现在的小时数
    var hoursFromNow: Int {
        return Calendar.current.dateComponents([.hour], from: Date(), to: self).hour ?? 0
    }
    
    /// 相对时间描述
    var relativeDescription: String {
        let now = Date()
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: now, to: self)
        
        if let years = components.year, years != 0 {
            return years > 0 ? "\(years)年后" : "\(-years)年前"
        } else if let months = components.month, months != 0 {
            return months > 0 ? "\(months)个月后" : "\(-months)个月前"
        } else if let days = components.day, days != 0 {
            if days == 1 {
                return "明天"
            } else if days == -1 {
                return "昨天"
            } else {
                return days > 0 ? "\(days)天后" : "\(-days)天前"
            }
        } else if let hours = components.hour, hours != 0 {
            return hours > 0 ? "\(hours)小时后" : "\(-hours)小时前"
        } else if let minutes = components.minute, minutes != 0 {
            return minutes > 0 ? "\(minutes)分钟后" : "\(-minutes)分钟前"
        } else {
            return "刚刚"
        }
    }
    
    /// 添加天数
    func addingDays(_ days: Int) -> Date {
        return Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// 添加小时
    func addingHours(_ hours: Int) -> Date {
        return Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }
    
    /// 添加分钟
    func addingMinutes(_ minutes: Int) -> Date {
        return Calendar.current.date(byAdding: .minute, value: minutes, to: self) ?? self
    }
    
    /// 获取一天的开始时间
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    /// 获取一天的结束时间
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// 获取一周的开始时间
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// 获取一月的开始时间
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// 获取一年的开始时间
    var startOfYear: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: self)
        return calendar.date(from: components) ?? self
    }
}

// MARK: - Double Extensions
extension Double {
    /// 格式化为价格字符串
    var formattedPrice: String {
        return String(format: DataFormats.currencyFormat, self)
    }
    
    /// 格式化为百分比字符串
    var formattedPercentage: String {
        return String(format: DataFormats.percentageFormat, self * 100)
    }
    
    /// 格式化为数字字符串
    var formattedNumber: String {
        return String(format: DataFormats.numberFormat, self)
    }
    
    /// 格式化为小数字符串
    var formattedDecimal: String {
        return String(format: DataFormats.decimalFormat, self)
    }
    
    /// 四舍五入到指定小数位
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

// MARK: - Int Extensions
extension Int {
    /// 格式化为数字字符串
    var formattedNumber: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
    
    /// 转换为时间间隔描述
    var timeIntervalDescription: String {
        if self < 60 {
            return "\(self)秒"
        } else if self < 3600 {
            let minutes = self / 60
            return "\(minutes)分钟"
        } else if self < 86400 {
            let hours = self / 3600
            return "\(hours)小时"
        } else {
            let days = self / 86400
            return "\(days)天"
        }
    }
}

// MARK: - Array Extensions
extension Array {
    /// 安全获取元素
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
    
    /// 移除重复元素（需要元素遵循Equatable协议）
    func removingDuplicates<T: Equatable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        var result: [Element] = []
        var seen: [T] = []
        
        for element in self {
            let key = element[keyPath: keyPath]
            if !seen.contains(key) {
                seen.append(key)
                result.append(element)
            }
        }
        
        return result
    }
    
    /// 分组
    func grouped<T: Hashable>(by keyPath: KeyPath<Element, T>) -> [T: [Element]] {
        return Dictionary(grouping: self) { $0[keyPath: keyPath] }
    }
    
    /// 安全的切片
    func safeSlice(from start: Int, to end: Int) -> ArraySlice<Element> {
        let safeStart = Swift.max(0, start)
        let safeEnd = Swift.min(count, end)
        guard safeStart < safeEnd else { return ArraySlice<Element>() }
        return self[safeStart..<safeEnd]
    }
}

// MARK: - Dictionary Extensions
extension Dictionary {
    /// 安全获取值
    func safeValue(for key: Key) -> Value? {
        return self[key]
    }
    
    /// 合并字典
    mutating func merge(_ other: [Key: Value]) {
        for (key, value) in other {
            self[key] = value
        }
    }
    
    /// 返回合并后的新字典
    func merged(with other: [Key: Value]) -> [Key: Value] {
        var result = self
        result.merge(other)
        return result
    }
}

// MARK: - Color Extensions
// 注意：Color的init(hex:)、hexString、亮度和饱和度调整方法已在AppColors.swift中定义

// MARK: - View Extensions
extension View {
    /// 条件修饰符
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    /// 条件修饰符（带else分支）
    @ViewBuilder
    func `if`<TrueContent: View, FalseContent: View>(
        _ condition: Bool,
        if trueTransform: (Self) -> TrueContent,
        else falseTransform: (Self) -> FalseContent
    ) -> some View {
        if condition {
            trueTransform(self)
        } else {
            falseTransform(self)
        }
    }
    
    /// 隐藏视图
    @ViewBuilder
    func hidden(_ shouldHide: Bool) -> some View {
        if shouldHide {
            self.hidden()
        } else {
            self
        }
    }
    
    /// 圆角边框
    func roundedBorder(
        radius: CGFloat = Layout.cornerRadius,
        color: Color = Color(ColorNames.border),
        lineWidth: CGFloat = Layout.borderWidth
    ) -> some View {
        self
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(color, lineWidth: lineWidth)
            )
    }
    
    /// 阴影效果
    func cardShadow(
        color: Color = Color(ColorNames.shadow),
        radius: CGFloat = Layout.shadowRadius,
        x: CGFloat = Layout.shadowOffset.width,
        y: CGFloat = Layout.shadowOffset.height
    ) -> some View {
        self.shadow(color: color.opacity(Layout.shadowOpacity), radius: radius, x: x, y: y)
    }
    
    /// 卡片样式
    func cardStyle(
        backgroundColor: Color = Color(ColorNames.surface),
        cornerRadius: CGFloat = Layout.cornerRadius,
        padding: CGFloat = Layout.padding
    ) -> some View {
        self
            .padding(padding)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .cardShadow()
    }
    
    /// 触觉反馈
    func hapticFeedback() -> some View {
        self.onTapGesture {
            #if canImport(UIKit)
            if AppConfig.UI.hapticFeedbackEnabled {
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
            }
            #endif
        }
    }
    
    /// 键盘工具栏
    func keyboardToolbar(done: @escaping () -> Void) -> some View {
        self.toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(Strings.Common.done) {
                    done()
                }
            }
        }
    }
    
    /// 导航栏样式
    func navigationBarStyle(
        backgroundColor: Color = Color(ColorNames.surface),
        foregroundColor: Color = Color(ColorNames.text)
    ) -> some View {
        self.toolbarBackground(backgroundColor, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
    }
    
    /// 错误提示
    func errorAlert(
        isPresented: Binding<Bool>,
        error: Error?
    ) -> some View {
        self.alert(
            "错误",
            isPresented: isPresented,
            presenting: error
        ) { _ in
            Button(Strings.Common.ok) { }
        } message: { error in
            Text(error.localizedDescription)
        }
    }
    
    /// 确认对话框
    func confirmationDialog(
        title: String,
        message: String? = nil,
        isPresented: Binding<Bool>,
        confirmAction: @escaping () -> Void,
        confirmTitle: String = Strings.Common.confirm,
        cancelTitle: String = Strings.Common.cancel
    ) -> some View {
        self.alert(
            title,
            isPresented: isPresented
        ) {
            Button(confirmTitle, role: .destructive) {
                confirmAction()
            }
            Button(cancelTitle, role: .cancel) { }
        } message: {
            if let message = message {
                Text(message)
            }
        }
    }
}

// MARK: - Binding Extensions
extension Binding {
    /// 映射绑定值
    func map<T>(
        get: @escaping (Value) -> T,
        set: @escaping (T) -> Value
    ) -> Binding<T> {
        Binding<T>(
            get: { get(self.wrappedValue) },
            set: { self.wrappedValue = set($0) }
        )
    }
    
    /// 可选值绑定
    func unwrap<T>(default defaultValue: T) -> Binding<T> where Value == T? {
        Binding<T>(
            get: { self.wrappedValue ?? defaultValue },
            set: { self.wrappedValue = $0 }
        )
    }
}

// MARK: - Publisher Extensions
extension Publisher {
    /// 延迟执行
    func delayedSink(
        delay: TimeInterval,
        receiveValue: @escaping (Output) -> Void
    ) -> AnyCancellable where Failure == Never {
        self
            .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
            .sink(receiveValue: receiveValue)
    }
    
    /// 防抖动
    func debounce(
        for interval: TimeInterval,
        scheduler: DispatchQueue = DispatchQueue.main
    ) -> Publishers.Debounce<Self, DispatchQueue> {
        self.debounce(for: .seconds(interval), scheduler: scheduler)
    }
    
    /// 节流
    func throttle(
        for interval: TimeInterval,
        scheduler: DispatchQueue = DispatchQueue.main,
        latest: Bool = true
    ) -> Publishers.Throttle<Self, DispatchQueue> {
        self.throttle(for: .seconds(interval), scheduler: scheduler, latest: latest)
    }
}

// MARK: - UserDefaults Extensions
extension UserDefaults {
    /// 安全设置对象
    func setObject<T: Codable>(_ object: T, forKey key: String) {
        if let data = try? JSONEncoder().encode(object) {
            set(data, forKey: key)
        }
    }
    
    /// 安全获取对象
    func getObject<T: Codable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
    
    /// 移除对象
    func removeObject(forKey key: String) {
        set(nil, forKey: key)
    }
}

// MARK: - Bundle Extensions
extension Bundle {
    /// 获取应用版本
    var appVersion: String {
        return infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }
    
    /// 获取构建号
    var buildNumber: String {
        return infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }
    
    /// 获取应用名称
    var appName: String {
        return infoDictionary?["CFBundleDisplayName"] as? String ?? 
               infoDictionary?["CFBundleName"] as? String ?? "App"
    }
    
    /// 获取Bundle标识符
    var bundleId: String {
        return bundleIdentifier ?? "com.unknown.app"
    }
}

// MARK: - Error Extensions
extension Error {
    /// 用户友好的错误描述
    var userFriendlyDescription: String {
        if let apiError = self as? APIError {
            return apiError.errorDescription ?? "API错误"
        }
        
        switch self {
        case let urlError as URLError:
            switch urlError.code {
            case .notConnectedToInternet:
                return Strings.Errors.networkError
            case .timedOut:
                return "请求超时，请重试"
            case .cannotFindHost:
                return "无法连接到服务器"
            default:
                return Strings.Errors.networkError
            }
        default:
            return localizedDescription
        }
    }
}

// MARK: - Notification Extensions
extension Notification.Name {
    static let userDidLogin = Notification.Name(NotificationNames.userDidLogin)
    static let userDidLogout = Notification.Name(NotificationNames.userDidLogout)
    static let userProfileDidUpdate = Notification.Name(NotificationNames.userProfileDidUpdate)
    static let itemDidCreate = Notification.Name(NotificationNames.itemDidCreate)
    static let itemDidUpdate = Notification.Name(NotificationNames.itemDidUpdate)
    static let itemDidDelete = Notification.Name(NotificationNames.itemDidDelete)
    static let itemDidConsume = Notification.Name(NotificationNames.itemDidConsume)
    static let locationDidCreate = Notification.Name(NotificationNames.locationDidCreate)
    static let locationDidUpdate = Notification.Name(NotificationNames.locationDidUpdate)
    static let locationDidDelete = Notification.Name(NotificationNames.locationDidDelete)
    static let categoryDidCreate = Notification.Name(NotificationNames.categoryDidCreate)
    static let categoryDidUpdate = Notification.Name(NotificationNames.categoryDidUpdate)
    static let categoryDidDelete = Notification.Name(NotificationNames.categoryDidDelete)
    static let networkStatusDidChange = Notification.Name(NotificationNames.networkStatusDidChange)
    static let appDidBecomeActive = Notification.Name(NotificationNames.appDidBecomeActive)
    static let appDidEnterBackground = Notification.Name(NotificationNames.appDidEnterBackground)
}