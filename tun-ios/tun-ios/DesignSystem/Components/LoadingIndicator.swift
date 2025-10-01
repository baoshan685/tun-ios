//
//  LoadingIndicator.swift
//  tun-ios
//
//  Created by AI Assistant
//

import SwiftUI

// MARK: - 加载指示器大小
enum LoadingIndicatorSize {
    case small
    case medium
    case large
    
    var dimension: CGFloat {
        switch self {
        case .small: return 16
        case .medium: return 24
        case .large: return 32
        }
    }
    
    var strokeWidth: CGFloat {
        switch self {
        case .small: return 2
        case .medium: return 3
        case .large: return 4
        }
    }
}

// MARK: - 加载指示器样式
enum LoadingIndicatorStyle {
    case circular
    case dots
    case pulse
    case wave
}

// MARK: - 加载指示器组件
struct LoadingIndicator: View {
    let size: LoadingIndicatorSize
    let color: Color
    let style: LoadingIndicatorStyle
    
    @State private var isAnimating = false
    
    init(
        size: LoadingIndicatorSize = .medium,
        color: Color = AppColors.primary,
        style: LoadingIndicatorStyle = .circular
    ) {
        self.size = size
        self.color = color
        self.style = style
    }
    
    var body: some View {
        Group {
            switch style {
            case .circular:
                circularIndicator
            case .dots:
                dotsIndicator
            case .pulse:
                pulseIndicator
            case .wave:
                waveIndicator
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    // MARK: - 圆形指示器
    private var circularIndicator: some View {
        Circle()
            .trim(from: 0, to: 0.7)
            .stroke(
                color,
                style: StrokeStyle(
                    lineWidth: size.strokeWidth,
                    lineCap: .round
                )
            )
            .frame(width: size.dimension, height: size.dimension)
            .rotationEffect(.degrees(isAnimating ? 360 : 0))
            .animation(
                .linear(duration: 1)
                .repeatForever(autoreverses: false),
                value: isAnimating
            )
    }
    
    // MARK: - 点状指示器
    private var dotsIndicator: some View {
        HStack(spacing: size.dimension * 0.2) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(color)
                    .frame(width: size.dimension * 0.3, height: size.dimension * 0.3)
                    .scaleEffect(isAnimating ? 1.0 : 0.5)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.2),
                        value: isAnimating
                    )
            }
        }
    }
    
    // MARK: - 脉冲指示器
    private var pulseIndicator: some View {
        Circle()
            .fill(color)
            .frame(width: size.dimension, height: size.dimension)
            .scaleEffect(isAnimating ? 1.2 : 0.8)
            .opacity(isAnimating ? 0.3 : 1.0)
            .animation(
                .easeInOut(duration: 1)
                .repeatForever(autoreverses: true),
                value: isAnimating
            )
    }
    
    // MARK: - 波浪指示器
    private var waveIndicator: some View {
        HStack(spacing: size.dimension * 0.1) {
            ForEach(0..<5, id: \.self) { index in
                RoundedRectangle(cornerRadius: size.dimension * 0.1)
                    .fill(color)
                    .frame(
                        width: size.dimension * 0.15,
                        height: isAnimating ? size.dimension : size.dimension * 0.5
                    )
                    .animation(
                        .easeInOut(duration: 0.8)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.1),
                        value: isAnimating
                    )
            }
        }
    }
    
    private func startAnimation() {
        isAnimating = true
    }
}

// MARK: - 全屏加载覆盖层
struct LoadingOverlay: View {
    let message: String?
    let backgroundColor: Color
    
    init(
        message: String? = nil,
        backgroundColor: Color = Color.black.opacity(0.3)
    ) {
        self.message = message
        self.backgroundColor = backgroundColor
    }
    
    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()
            
            VStack(spacing: AppSpacing.md) {
                LoadingIndicator(size: .large, style: .circular)
                
                if let message = message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(AppSpacing.xl)
            .background(
                RoundedRectangle(cornerRadius: AppCornerRadius.large)
                    .fill(AppColors.surface)
                    .shadow(
                        color: AppColors.shadow.opacity(0.2),
                        radius: 20,
                        x: 0,
                        y: 10
                    )
            )
        }
    }
}

// MARK: - 内联加载状态
struct InlineLoadingState: View {
    let message: String
    let size: LoadingIndicatorSize
    
    init(
        message: String = "加载中...",
        size: LoadingIndicatorSize = .medium
    ) {
        self.message = message
        self.size = size
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            LoadingIndicator(size: size, style: .circular)
            
            Text(message)
                .font(size == .small ? .caption : .subheadline)
                .foregroundColor(AppColors.textSecondary)
        }
        .padding(.vertical, AppSpacing.sm)
    }
}

// MARK: - 按钮加载状态
struct ButtonLoadingState: View {
    let isLoading: Bool
    let title: String
    let loadingTitle: String?
    
    init(
        isLoading: Bool,
        title: String,
        loadingTitle: String? = nil
    ) {
        self.isLoading = isLoading
        self.title = title
        self.loadingTitle = loadingTitle
    }
    
    var body: some View {
        HStack(spacing: AppSpacing.sm) {
            if isLoading {
                LoadingIndicator(size: .small, color: .white, style: .circular)
            }
            
            Text(isLoading ? (loadingTitle ?? "处理中...") : title)
                .font(.body.weight(.medium))
        }
        .animation(.easeInOut(duration: 0.2), value: isLoading)
    }
}

// MARK: - View扩展
extension View {
    func loadingOverlay(isLoading: Bool, message: String = "加载中...") -> some View {
        ZStack {
            self
            
            if isLoading {
                LoadingOverlay(message: message)
            }
        }
    }
}

// MARK: - 预览
struct LoadingIndicator_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            // 不同大小的圆形指示器
            HStack(spacing: 20) {
                LoadingIndicator(size: .small, style: .circular)
                LoadingIndicator(size: .medium, style: .circular)
                LoadingIndicator(size: .large, style: .circular)
            }
            
            // 不同样式的指示器
            VStack(spacing: 20) {
                LoadingIndicator(size: .medium, style: .circular)
                LoadingIndicator(size: .medium, style: .dots)
                LoadingIndicator(size: .medium, style: .pulse)
                LoadingIndicator(size: .medium, style: .wave)
            }
            
            // 内联加载状态
            InlineLoadingState(message: "正在加载数据...")
            
            // 按钮加载状态
            VStack(spacing: 10) {
                ButtonLoadingState(isLoading: false, title: "提交")
                ButtonLoadingState(isLoading: true, title: "提交", loadingTitle: "提交中...")
            }
            .padding()
            .background(AppColors.primary)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
        }
        .padding()
        .background(AppColors.background)
    }
}