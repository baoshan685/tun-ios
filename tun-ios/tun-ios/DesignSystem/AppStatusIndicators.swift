//
//  AppStatusIndicators.swift
//  tun-ios
//
//  Created by AI Assistant
//

import SwiftUI

// MARK: - Status Badge
struct StatusBadge: View {
    let text: String
    let status: StatusType
    let size: BadgeSize
    
    enum StatusType {
        case normal
        case expiring
        case expired
        case lowStock
        case outOfStock
        case success
        case warning
        case error
        case info
        
        var color: Color {
            switch self {
            case .normal: return .appSuccess
            case .expiring: return .appWarning
            case .expired: return .appError
            case .lowStock: return .appWarning
            case .outOfStock: return .appError
            case .success: return .appSuccess
            case .warning: return .appWarning
            case .error: return .appError
            case .info: return .appInfo
            }
        }
        
        var backgroundColor: Color {
            color.opacity(0.1)
        }
        
        var textColor: Color {
            color
        }
    }
    
    enum BadgeSize {
        case small
        case medium
        case large
        
        var font: Font {
            switch self {
            case .small: return Font.appFont(.caption2, weight: .medium)
            case .medium: return Font.appFont(.caption1, weight: .medium)
            case .large: return Font.appFont(.body, weight: .medium)
            }
        }
        
        var padding: EdgeInsets {
            switch self {
            case .small: return EdgeInsets(top: 2, leading: 6, bottom: 2, trailing: 6)
            case .medium: return EdgeInsets(top: 4, leading: 8, bottom: 4, trailing: 8)
            case .large: return EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
            }
        }
        
        var cornerRadius: CGFloat {
            switch self {
            case .small: return 4
            case .medium: return 6
            case .large: return 8
            }
        }
    }
    
    init(_ text: String, status: StatusType, size: BadgeSize = .medium) {
        self.text = text
        self.status = status
        self.size = size
    }
    
    var body: some View {
        Text(text)
            .font(size.font)
            .foregroundColor(status.textColor)
            .padding(size.padding)
            .background(
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .fill(status.backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: size.cornerRadius)
                            .stroke(status.color.opacity(0.3), lineWidth: 0.5)
                    )
            )
    }
}

// MARK: - Progress Indicator
struct ProgressIndicator: View {
    let progress: Double
    let color: Color
    let backgroundColor: Color
    let height: CGFloat
    let cornerRadius: CGFloat
    let showPercentage: Bool
    
    init(
        progress: Double,
        color: Color = .appPrimary,
        backgroundColor: Color = .appNeutral200,
        height: CGFloat = 8,
        cornerRadius: CGFloat = 4,
        showPercentage: Bool = false
    ) {
        self.progress = max(0, min(1, progress))
        self.color = color
        self.backgroundColor = backgroundColor
        self.height = height
        self.cornerRadius = cornerRadius
        self.showPercentage = showPercentage
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.tiny) {
            if showPercentage {
                HStack {
                    Spacer()
                    Text("\(Int(progress * 100))%")
                        .font(Font.appFont(.caption1, weight: .medium))
                        .foregroundColor(.appNeutral600)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(backgroundColor)
                        .frame(height: height)
                    
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(color)
                        .frame(
                            width: geometry.size.width * progress,
                            height: height
                        )
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: height)
        }
    }
}

// MARK: - Notification Dot
struct NotificationDot: View {
    let count: Int
    let maxCount: Int
    let size: DotSize
    
    enum DotSize {
        case small
        case medium
        case large
        
        var diameter: CGFloat {
            switch self {
            case .small: return 8
            case .medium: return 12
            case .large: return 16
            }
        }
        
        var font: Font {
            switch self {
            case .small: return Font.appFont(.caption2, weight: .bold)
            case .medium: return Font.appFont(.caption1, weight: .bold)
            case .large: return Font.appFont(.body, weight: .bold)
            }
        }
    }
    
    init(count: Int = 0, maxCount: Int = 99, size: DotSize = .medium) {
        self.count = count
        self.maxCount = maxCount
        self.size = size
    }
    
    var body: some View {
        Group {
            if count > 0 {
                if count <= maxCount {
                    Text("\(count)")
                        .font(size.font)
                        .foregroundColor(.white)
                        .frame(minWidth: size.diameter, minHeight: size.diameter)
                        .padding(.horizontal, count > 9 ? 4 : 0)
                        .background(
                            Capsule()
                                .fill(Color.appError)
                        )
                } else {
                    Text("\(maxCount)+")
                        .font(size.font)
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)
                        .frame(minHeight: size.diameter)
                        .background(
                            Capsule()
                                .fill(Color.appError)
                        )
                }
            } else {
                Circle()
                    .fill(Color.appError)
                    .frame(width: size.diameter, height: size.diameter)
            }
        }
    }
}

// MARK: - Simple Loading Indicator
struct SimpleLoadingIndicator: View {
    let size: CGFloat
    let color: Color
    @State private var isAnimating = false
    
    init(size: CGFloat = 24, color: Color = .appPrimary) {
        self.size = size
        self.color = color
    }
    
    var body: some View {
        Circle()
            .trim(from: 0, to: 0.7)
            .stroke(
                AngularGradient(
                    colors: [color.opacity(0.1), color],
                    center: .center
                ),
                style: StrokeStyle(lineWidth: 3, lineCap: .round)
            )
            .frame(width: size, height: size)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(
                .linear(duration: 1)
                .repeatForever(autoreverses: false),
                value: isAnimating
            )
            .onAppear {
                isAnimating = true
            }
    }
}

// MARK: - Connection Status
struct ConnectionStatus: View {
    let isConnected: Bool
    let showText: Bool
    
    init(isConnected: Bool, showText: Bool = true) {
        self.isConnected = isConnected
        self.showText = showText
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.tiny) {
            Circle()
                .fill(isConnected ? Color.appSuccess : Color.appError)
                .frame(width: 8, height: 8)
                .animation(.easeInOut(duration: 0.3), value: isConnected)
            
            if showText {
                Text(isConnected ? "已连接" : "未连接")
                    .font(Font.appFont(.caption1, weight: .medium))
                    .foregroundColor(isConnected ? .appSuccess : .appError)
            }
        }
    }
}

// MARK: - Preview
struct AppStatusIndicators_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: AppSpacing.large) {
                // Status Badges
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    Text("Status Badges")
                        .font(Font.appFont(.headline))
                    
                    VStack(alignment: .leading, spacing: AppSpacing.small) {
                        HStack {
                            StatusBadge("正常", status: .normal, size: .small)
                            StatusBadge("即将过期", status: .expiring, size: .medium)
                            StatusBadge("已过期", status: .expired, size: .large)
                        }
                        
                        HStack {
                            StatusBadge("库存不足", status: .lowStock)
                            StatusBadge("缺货", status: .outOfStock)
                            StatusBadge("成功", status: .success)
                        }
                    }
                }
                .baseCard()
                
                // Progress Indicators
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    Text("Progress Indicators")
                        .font(Font.appFont(.headline))
                    
                    VStack(spacing: AppSpacing.medium) {
                        ProgressIndicator(progress: 0.3, showPercentage: true)
                        ProgressIndicator(progress: 0.7, color: .appWarning)
                        ProgressIndicator(progress: 0.9, color: .appSuccess, height: 12)
                    }
                }
                .baseCard()
                
                // Notification Dots
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    Text("Notification Dots")
                        .font(Font.appFont(.headline))
                    
                    HStack(spacing: AppSpacing.large) {
                        VStack {
                            ZStack {
                                Image(systemName: "bell")
                                    .font(.title2)
                                VStack {
                                    HStack {
                                        Spacer()
                                        NotificationDot(count: 5, size: .small)
                                    }
                                    Spacer()
                                }
                            }
                            .frame(width: 40, height: 40)
                            Text("5 notifications")
                                .font(Font.appFont(.caption1))
                        }
                        
                        VStack {
                            ZStack {
                                Image(systemName: "message")
                                    .font(.title2)
                                VStack {
                                    HStack {
                                        Spacer()
                                        NotificationDot(count: 99, size: .medium)
                                    }
                                    Spacer()
                                }
                            }
                            .frame(width: 40, height: 40)
                            Text("99 messages")
                                .font(Font.appFont(.caption1))
                        }
                        
                        VStack {
                            ZStack {
                                Image(systemName: "envelope")
                                    .font(.title2)
                                VStack {
                                    HStack {
                                        Spacer()
                                        NotificationDot(count: 150, size: .large)
                                    }
                                    Spacer()
                                }
                            }
                            .frame(width: 40, height: 40)
                            Text("150+ emails")
                                .font(Font.appFont(.caption1))
                        }
                    }
                }
                .baseCard()
                
                // Loading and Connection Status
                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    Text("Status Indicators")
                        .font(Font.appFont(.headline))
                    
                    HStack(spacing: AppSpacing.large) {
                        VStack {
                            SimpleLoadingIndicator()
                            Text("Loading")
                                .font(Font.appFont(.caption1))
                        }
                        
                        VStack {
                            ConnectionStatus(isConnected: true)
                            Text("Connected")
                                .font(Font.appFont(.caption1))
                        }
                        
                        VStack {
                            ConnectionStatus(isConnected: false)
                            Text("Disconnected")
                                .font(Font.appFont(.caption1))
                        }
                    }
                }
                .baseCard()
            }
            .padding(AppSpacing.large)
        }
        .background(Color.appBackground)
    }
}