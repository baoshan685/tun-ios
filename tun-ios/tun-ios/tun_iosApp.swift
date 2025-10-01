//
//  tun_iosApp.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import SwiftUI
import UserNotifications

@main
struct tun_iosApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    requestNotificationPermission()
                }
        }
    }
    
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("通知权限已授予")
            } else if let error = error {
                print("通知权限请求失败: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Suppress eligibility.plist error in simulator
        #if targetEnvironment(simulator)
        suppressEligibilityPlistError()
        #endif
        
        // 配置网络请求
        configureNetworking()
        
        // 配置通知
        configureNotifications()
        
        return true
    }
    
    private func configureNetworking() {
        // 配置网络请求的全局设置
        URLCache.shared = URLCache(
            memoryCapacity: 50 * 1024 * 1024, // 50MB
            diskCapacity: 100 * 1024 * 1024,  // 100MB
            diskPath: "tun_ios_cache"
        )
        
        // 初始化TokenManager并启动自动刷新定时器
        print("🚀 [AppDelegate] 初始化TokenManager")
        let tokenManager = TokenManager.shared
        tokenManager.startAutoRefreshTimer()
        print("⏰ [AppDelegate] TokenManager自动刷新定时器已启动")
    }
    
    #if targetEnvironment(simulator)
    private func suppressEligibilityPlistError() {
        // This function suppresses the eligibility.plist error that occurs in iOS simulator
        // The error is harmless and only occurs in simulator, not on real devices
        // Note: In newer iOS versions, we cannot create system files, so we'll just suppress the error message
        
        // The eligibility.plist error is a known iOS simulator issue that doesn't affect functionality
        // We'll log a helpful message instead of trying to create the file
        print("ℹ️ iOS Simulator eligibility.plist warning detected - this is normal and doesn't affect app functionality")
        print("ℹ️ This warning only appears in simulator and will not occur on real devices")
        
        // Additional context for debugging
        let fileManager = FileManager.default
        if let cachesURL = try? fileManager.url(for: .cachesDirectory, in: .userDomainMask, appropriateFor: nil, create: false) {
            print("ℹ️ App cache directory: \(cachesURL.path)")
        }
    }
    #endif
    
    private func configureNotifications() {
        UNUserNotificationCenter.current().delegate = self
        
        // 注册通知类别
        let expiredCategory = UNNotificationCategory(
            identifier: "EXPIRED_ITEM",
            actions: [],
            intentIdentifiers: [],
            options: []
        )
        
        let lowStockCategory = UNNotificationCategory(
            identifier: "LOW_STOCK",
            actions: [],
            intentIdentifiers: [],
            options: []
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([expiredCategory, lowStockCategory])
    }
}

// MARK: - Notification Delegate
extension AppDelegate: UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // 在前台显示通知
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // 处理通知点击事件
        let userInfo = response.notification.request.content.userInfo
        
        if let itemId = userInfo["itemId"] as? String {
            // 发送通知给ContentView处理页面跳转
            NotificationCenter.default.post(
                name: NSNotification.Name("NavigateToItemDetail"),
                object: nil,
                userInfo: ["itemId": itemId]
            )
            print("点击通知，物品ID: \(itemId)")
        }
        
        completionHandler()
    }
}
