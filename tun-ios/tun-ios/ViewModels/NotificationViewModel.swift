//
//  NotificationViewModel.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Combine

@MainActor
class NotificationViewModel: ObservableObject {
    @Published var statistics = NotificationStatistics()
    @Published var settings = NotificationSettings()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let notificationManager = NotificationManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadStatistics()
        loadSettings()
    }
    
    // MARK: - Public Methods
    
    func loadStatistics() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let stats = await notificationManager.getNotificationStatistics()
                await MainActor.run {
                    self.statistics = stats
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func loadSettings() {
        settings = notificationManager.getNotificationSettings()
    }
    
    func updateSettings(_ newSettings: NotificationSettings) {
        settings = newSettings
        notificationManager.updateNotificationSettings(newSettings)
    }
    
    func requestPermission() async -> Bool {
        return await notificationManager.requestPermission()
    }
    
    func clearAllNotifications() {
        notificationManager.cancelAllNotifications()
        notificationManager.clearDeliveredNotifications()
        loadStatistics()
    }
    
    // MARK: - Computed Properties
    
    var totalReminders: Int {
        statistics.pendingCount + statistics.deliveredCount
    }
    
    var hasPermission: Bool {
        // 这里可以添加权限检查逻辑
        return true
    }
}