//
//  NotificationManager.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import UserNotifications
import Combine

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    
    @Published var isAuthorized = false
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        checkAuthorizationStatus()
        loadNotificationSettings()
    }
    
    private func loadNotificationSettings() {
        notificationSettings = NotificationSettings(
            isEnabled: UserDefaults.standard.object(forKey: "notificationEnabled") as? Bool ?? true,
            expiryRemindersEnabled: UserDefaults.standard.object(forKey: "expiryRemindersEnabled") as? Bool ?? true,
            lowStockRemindersEnabled: UserDefaults.standard.object(forKey: "lowStockRemindersEnabled") as? Bool ?? true,
            reminderDaysBefore: UserDefaults.standard.object(forKey: "reminderDaysBefore") as? Int ?? 3,
            soundEnabled: UserDefaults.standard.object(forKey: "soundEnabled") as? Bool ?? true,
            badgeEnabled: UserDefaults.standard.object(forKey: "badgeEnabled") as? Bool ?? true
        )
    }
    
    // MARK: - 权限管理
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
            }
            
            if let error = error {
                print("通知权限请求失败: \(error.localizedDescription)")
            }
        }
    }
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run {
                self.isAuthorized = granted
            }
            return granted
        } catch {
            print("通知权限请求失败: \(error.localizedDescription)")
            return false
        }
    }
    
    private func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // MARK: - 过期提醒
    func scheduleExpiryReminder(for item: Item, daysBefore: Int = 3) {
        guard isAuthorized, let expiryDate = item.expiryDate else { return }
        
        let reminderDate = Calendar.current.date(byAdding: .day, value: -daysBefore, to: expiryDate)
        guard let reminderDate = reminderDate, reminderDate > Date() else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "物品即将过期"
        content.body = "\(item.name) 将在 \(daysBefore) 天后过期，请及时使用"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "EXPIRED_ITEM"
        content.userInfo = [
            "itemId": String(item.id),
            "type": "expiry",
            "itemName": item.name
        ]
        
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminderDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let identifier = "expiry_\(item.id)_\(daysBefore)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("添加过期提醒失败: \(error.localizedDescription)")
            } else {
                print("已为物品 \(item.name) 设置过期提醒")
            }
        }
    }
    
    // MARK: - 库存不足提醒
    func scheduleLowStockReminder(for item: Item) {
        guard isAuthorized, item.quantity <= 1 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "库存不足提醒"
        content.body = "\(item.name) 库存不足，当前剩余 \(item.quantity) \(item.unit)"
        content.sound = .default
        content.badge = 1
        content.categoryIdentifier = "LOW_STOCK"
        content.userInfo = [
            "itemId": String(item.id),
            "type": "lowStock",
            "itemName": item.name
        ]
        
        // 立即触发通知
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        
        let identifier = "lowstock_\(item.id)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("添加库存不足提醒失败: \(error.localizedDescription)")
            } else {
                print("已为物品 \(item.name) 设置库存不足提醒")
            }
        }
    }
    
    // MARK: - 批量设置提醒
    func scheduleRemindersForItems(_ items: [Item], daysBefore: Int = 3) {
        for item in items {
            // 设置过期提醒
            if item.expiryDate != nil {
                scheduleExpiryReminder(for: item, daysBefore: daysBefore)
            }
            
            // 设置库存不足提醒
            if item.quantity <= 1 {
                scheduleLowStockReminder(for: item)
            }
        }
    }
    
    // MARK: - 取消提醒
    func cancelExpiryReminder(for itemId: String, daysBefore: Int = 3) {
        let identifier = "expiry_\(itemId)_\(daysBefore)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func cancelLowStockReminder(for itemId: String) {
        let identifier = "lowstock_\(itemId)"
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func cancelAllReminders(for itemId: String) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiersToRemove = requests
                .filter { $0.content.userInfo["itemId"] as? String == itemId }
                .map { $0.identifier }
            
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - 查询提醒
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests(completionHandler: completion)
    }
    
    func getDeliveredNotifications(completion: @escaping ([UNNotification]) -> Void) {
        UNUserNotificationCenter.current().getDeliveredNotifications(completionHandler: completion)
    }
    
    // MARK: - 清除已显示的通知
    func clearDeliveredNotifications() {
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
    
    func clearDeliveredNotification(withIdentifier identifier: String) {
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [identifier])
    }
    
    // MARK: - 定期检查和更新提醒
    func updateRemindersForAllItems(_ items: [Item], daysBefore: Int = 3) {
        // 先取消所有现有的提醒
        cancelAllNotifications()
        
        // 重新设置提醒
        scheduleRemindersForItems(items, daysBefore: daysBefore)
    }
    
    // MARK: - 测试通知
    func sendTestNotification() {
        guard isAuthorized else {
            print("没有通知权限")
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "测试通知"
        content.body = "这是一个测试通知，用于验证通知功能是否正常工作"
        content.sound = .default
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "test_notification", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("发送测试通知失败: \(error.localizedDescription)")
            } else {
                print("测试通知已发送")
            }
        }
    }
    
    // MARK: - 通知统计
    func getNotificationStatistics(completion: @escaping (NotificationStatistics) -> Void) {
        var statistics = NotificationStatistics()
        
        let group = DispatchGroup()
        
        // 获取待发送的通知
        group.enter()
        getPendingNotifications { requests in
            statistics.pendingCount = requests.count
            statistics.expiryReminders = requests.filter { $0.content.categoryIdentifier == "EXPIRED_ITEM" }.count
            statistics.lowStockReminders = requests.filter { $0.content.categoryIdentifier == "LOW_STOCK" }.count
            group.leave()
        }
        
        // 获取已发送的通知
        group.enter()
        getDeliveredNotifications { notifications in
            statistics.deliveredCount = notifications.count
            group.leave()
        }
        
        group.notify(queue: .main) {
            completion(statistics)
        }
    }
    
    func getNotificationStatistics() async -> NotificationStatistics {
        return await withCheckedContinuation { continuation in
            getNotificationStatistics { statistics in
                continuation.resume(returning: statistics)
            }
        }
    }
    
    // MARK: - 通知设置管理
    private var notificationSettings = NotificationSettings.default
    
    func getNotificationSettings() -> NotificationSettings {
        return notificationSettings
    }
    
    func updateNotificationSettings(_ settings: NotificationSettings) {
        notificationSettings = settings
        // 这里可以添加持久化逻辑，比如保存到UserDefaults
        UserDefaults.standard.set(settings.isEnabled, forKey: "notificationEnabled")
        UserDefaults.standard.set(settings.expiryRemindersEnabled, forKey: "expiryRemindersEnabled")
        UserDefaults.standard.set(settings.lowStockRemindersEnabled, forKey: "lowStockRemindersEnabled")
        UserDefaults.standard.set(settings.reminderDaysBefore, forKey: "reminderDaysBefore")
        UserDefaults.standard.set(settings.soundEnabled, forKey: "soundEnabled")
        UserDefaults.standard.set(settings.badgeEnabled, forKey: "badgeEnabled")
    }
}

// MARK: - 通知统计数据模型
struct NotificationStatistics {
    var pendingCount: Int = 0
    var deliveredCount: Int = 0
    var expiryReminders: Int = 0
    var lowStockReminders: Int = 0
}

// MARK: - 通知设置
struct NotificationSettings {
    var isEnabled: Bool = true
    var expiryRemindersEnabled: Bool = true
    var lowStockRemindersEnabled: Bool = true
    var reminderDaysBefore: Int = 3
    var soundEnabled: Bool = true
    var badgeEnabled: Bool = true
    
    static let `default` = NotificationSettings()
}

// MARK: - 扩展：便捷方法
extension NotificationManager {
    func scheduleReminderIfNeeded(for item: Item, settings: NotificationSettings = .default) {
        guard settings.isEnabled else { return }
        
        if settings.expiryRemindersEnabled && item.expiryDate != nil {
            scheduleExpiryReminder(for: item, daysBefore: settings.reminderDaysBefore)
        }
        
        if settings.lowStockRemindersEnabled && item.quantity <= 1 {
            scheduleLowStockReminder(for: item)
        }
    }
    
    func updateReminderForItem(_ item: Item, settings: NotificationSettings = .default) {
        // 先取消该物品的所有提醒
        cancelAllReminders(for: String(item.id))
        
        // 重新设置提醒
        scheduleReminderIfNeeded(for: item, settings: settings)
    }
}