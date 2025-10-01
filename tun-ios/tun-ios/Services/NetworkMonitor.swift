//
//  NetworkMonitor.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import Network
import Combine
import SwiftUI

/// 网络监控器
class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    @Published var isConnected = false
    @Published var connectionType: ConnectionType = .unknown
    @Published var isExpensive = false
    @Published var isConstrained = false
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private let logger = Logger.shared
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        startMonitoring()
        setupNotifications()
    }
    
    deinit {
        stopMonitoring()
    }
    
    // MARK: - 监控控制
    
    /// 开始监控
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.updateNetworkStatus(path)
            }
        }
        
        monitor.start(queue: queue)
        logger.info("Network monitoring started")
    }
    
    /// 停止监控
    private func stopMonitoring() {
        monitor.cancel()
        logger.info("Network monitoring stopped")
    }
    
    // MARK: - 状态更新
    
    private func updateNetworkStatus(_ path: NWPath) {
        let wasConnected = isConnected
        let previousType = connectionType
        
        isConnected = path.status == .satisfied
        connectionType = getConnectionType(from: path)
        isExpensive = path.isExpensive
        isConstrained = path.isConstrained
        
        // 记录状态变化
        if wasConnected != isConnected {
            logger.info("Network connection changed: \(isConnected ? "Connected" : "Disconnected")")
            
            // 发送通知
            NotificationCenter.default.post(
                name: isConnected ? .networkConnected : .networkDisconnected,
                object: nil,
                userInfo: ["connectionType": connectionType.rawValue]
            )
        }
        
        if previousType != connectionType {
            logger.info("Network type changed: \(previousType.rawValue) -> \(connectionType.rawValue)")
            
            NotificationCenter.default.post(
                name: .networkTypeChanged,
                object: nil,
                userInfo: [
                    "previousType": previousType.rawValue,
                    "currentType": connectionType.rawValue
                ]
            )
        }
        
        // 记录网络质量信息
        logNetworkQuality()
    }
    
    private func getConnectionType(from path: NWPath) -> ConnectionType {
        if path.usesInterfaceType(.wifi) {
            return .wifi
        } else if path.usesInterfaceType(.cellular) {
            return .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            return .ethernet
        } else if path.usesInterfaceType(.other) {
            return .other
        } else {
            return .unknown
        }
    }
    
    private func logNetworkQuality() {
        var qualityInfo: [String] = []
        
        if isExpensive {
            qualityInfo.append("expensive")
        }
        
        if isConstrained {
            qualityInfo.append("constrained")
        }
        
        let quality = qualityInfo.isEmpty ? "normal" : qualityInfo.joined(separator: ", ")
        logger.debug("Network quality: \(connectionType.rawValue) (\(quality))")
    }
    
    // MARK: - 公共方法
    
    /// 检查网络连接
    func checkConnection(completion: @escaping (Bool) -> Void) {
        // 立即返回当前状态
        completion(isConnected)
        
        // 如果没有连接，尝试ping测试
        if !isConnected {
            performConnectivityTest { result in
                DispatchQueue.main.async {
                    completion(result)
                }
            }
        }
    }
    
    /// 执行连接测试
    private func performConnectivityTest(completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: AppConfig.API.baseURL) else {
            completion(false)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 5.0
        
        URLSession.shared.dataTask(with: request) { _, response, error in
            let isReachable = error == nil && (response as? HTTPURLResponse)?.statusCode != nil
            completion(isReachable)
        }.resume()
    }
    
    /// 获取网络状态描述
    func getStatusDescription() -> String {
        if !isConnected {
            return "无网络连接"
        }
        
        var description = connectionType.description
        
        if isExpensive {
            description += " (计费网络)"
        }
        
        if isConstrained {
            description += " (受限网络)"
        }
        
        return description
    }
    
    /// 是否应该限制数据使用
    var shouldLimitDataUsage: Bool {
        return isExpensive || isConstrained || connectionType == .cellular
    }
    
    /// 是否适合大文件传输
    var isSuitableForLargeTransfers: Bool {
        return isConnected && !isExpensive && !isConstrained && connectionType == .wifi
    }
    
    /// 获取推荐的图片质量
    func getRecommendedImageQuality() -> ImageQuality {
        if !isConnected {
            return .low
        }
        
        if shouldLimitDataUsage {
            return .medium
        }
        
        return .high
    }
    
    /// 获取推荐的缓存策略
    func getRecommendedCachePolicy() -> URLRequest.CachePolicy {
        if !isConnected {
            return .returnCacheDataDontLoad
        }
        
        if shouldLimitDataUsage {
            return .returnCacheDataElseLoad
        }
        
        return .useProtocolCachePolicy
    }
    
    // MARK: - 通知设置
    
    private func setupNotifications() {
        // 监听应用状态变化
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.logger.debug("App became active, checking network status")
            }
            .store(in: &cancellables)
        
        NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)
            .sink { [weak self] _ in
                self?.logger.debug("App entered background")
            }
            .store(in: &cancellables)
    }
    
    // MARK: - 网络统计
    
    /// 获取网络统计信息
    func getNetworkStatistics() -> NetworkStatistics {
        let logEntries = logger.getAllLogEntries()
        let networkEntries = logEntries.filter { $0.message.contains("Network") }
        
        let connectionChanges = networkEntries.filter { 
            $0.message.contains("connection changed") 
        }.count
        
        let typeChanges = networkEntries.filter { 
            $0.message.contains("type changed") 
        }.count
        
        return NetworkStatistics(
            currentConnectionType: connectionType,
            isCurrentlyConnected: isConnected,
            isExpensive: isExpensive,
            isConstrained: isConstrained,
            connectionChanges: connectionChanges,
            typeChanges: typeChanges,
            lastStatusChange: networkEntries.last?.timestamp
        )
    }
}

// MARK: - 连接类型
enum ConnectionType: String, CaseIterable {
    case wifi = "WiFi"
    case cellular = "Cellular"
    case ethernet = "Ethernet"
    case other = "Other"
    case unknown = "Unknown"
    
    var description: String {
        switch self {
        case .wifi:
            return "WiFi网络"
        case .cellular:
            return "蜂窝网络"
        case .ethernet:
            return "以太网"
        case .other:
            return "其他网络"
        case .unknown:
            return "未知网络"
        }
    }
    
    var icon: String {
        switch self {
        case .wifi:
            return "wifi"
        case .cellular:
            return "antenna.radiowaves.left.and.right"
        case .ethernet:
            return "cable.connector"
        case .other:
            return "network"
        case .unknown:
            return "questionmark.circle"
        }
    }
}

// MARK: - 图片质量
enum ImageQuality: String, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    var compressionQuality: CGFloat {
        switch self {
        case .low:
            return 0.3
        case .medium:
            return 0.7
        case .high:
            return 0.9
        }
    }
    
    var maxDimension: CGFloat {
        switch self {
        case .low:
            return 512
        case .medium:
            return 1024
        case .high:
            return 2048
        }
    }
}

// MARK: - 网络统计
struct NetworkStatistics {
    let currentConnectionType: ConnectionType
    let isCurrentlyConnected: Bool
    let isExpensive: Bool
    let isConstrained: Bool
    let connectionChanges: Int
    let typeChanges: Int
    let lastStatusChange: Date?
    
    var stabilityScore: Double {
        // 基于连接变化次数计算稳定性分数
        let totalChanges = connectionChanges + typeChanges
        if totalChanges == 0 {
            return 1.0
        }
        
        // 假设24小时内变化次数越少，稳定性越高
        let maxAcceptableChanges = 10
        let score = max(0, Double(maxAcceptableChanges - totalChanges) / Double(maxAcceptableChanges))
        return score
    }
}

// MARK: - SwiftUI集成
struct NetworkStatusView: View {
    @StateObject private var networkMonitor = NetworkMonitor.shared
    
    var body: some View {
        HStack {
            Image(systemName: networkMonitor.connectionType.icon)
                .foregroundColor(networkMonitor.isConnected ? .green : .red)
            
            Text(networkMonitor.getStatusDescription())
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct NetworkStatusModifier: ViewModifier {
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @State private var showingOfflineAlert = false
    
    func body(content: Content) -> some View {
        content
            .onChange(of: networkMonitor.isConnected, initial: false) { _, isConnected in
                if !isConnected {
                    showingOfflineAlert = true
                }
            }
            .alert("网络连接已断开", isPresented: $showingOfflineAlert) {
                Button("确定") {
                    showingOfflineAlert = false
                }
            } message: {
                Text("请检查您的网络连接")
            }
    }
}

extension View {
    /// 添加网络状态监控
    func withNetworkMonitoring() -> some View {
        modifier(NetworkStatusModifier())
    }
}

// MARK: - 通知扩展
extension Notification.Name {
    static let networkConnected = Notification.Name("networkConnected")
    static let networkDisconnected = Notification.Name("networkDisconnected")
    static let networkTypeChanged = Notification.Name("networkTypeChanged")
}

// MARK: - 便捷访问
extension NetworkMonitor {
    /// 当前网络是否可用
    static var isNetworkAvailable: Bool {
        return shared.isConnected
    }
    
    /// 当前连接类型
    static var currentConnectionType: ConnectionType {
        return shared.connectionType
    }
    
    /// 是否应该限制数据使用
    static var shouldLimitDataUsage: Bool {
        return shared.shouldLimitDataUsage
    }
}