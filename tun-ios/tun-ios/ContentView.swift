//
//  ContentView.swift
//  tun-ios
//
//  Created by Apple on 2025/1/8.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var authManager = AuthViewModel()
    @StateObject private var itemViewModel = ItemViewModel()
    @StateObject private var aiViewModel = AIViewModel()
    @StateObject private var orderImportViewModel = OrderImportViewModel()
    @StateObject private var notificationViewModel = NotificationViewModel()
    @StateObject private var locationViewModel = LocationViewModel()
    @State private var isLoading = true
    
    var body: some View {
        ZStack {
            // 背景
            AppColors.background
                .ignoresSafeArea()
            
            if isLoading {
                SplashScreenView(
                    authManager: authManager,
                    onLoadingComplete: {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isLoading = false
                        }
                    }
                )
                .transition(.opacity)
            } else {
                if authManager.isAuthenticated {
                    MainTabView()
                        .environmentObject(authManager)
                        .environmentObject(itemViewModel)
                        .environmentObject(aiViewModel)
                        .environmentObject(orderImportViewModel)
                        .environmentObject(notificationViewModel)
                        .environmentObject(locationViewModel)
                        .pageTransition(.slide, direction: .trailing)
                        .onAppear {
                            print("🏠 [ContentView] 显示主界面 - 用户已认证")
                        }
                } else {
                    LoginView()
                        .environmentObject(authManager)
                        .onAppear {
                            print("🔐 [ContentView] 显示登录界面 - 用户未认证")
                        }
                }
            }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isLoading)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: authManager.isAuthenticated)
        .onChange(of: authManager.isAuthenticated, initial: false) { oldValue, newValue in
            print("🔄 [ContentView] 认证状态变化: \(newValue)")
            print("🔐 [ContentView] isLoading: \(isLoading)")
            print("⏳ [ContentView] authManager.isLoading: \(authManager.isLoading)")
            if let user = authManager.currentUser {
                print("👤 [ContentView] 当前用户: \(user.username)")
            } else {
                print("👤 [ContentView] 当前用户: 无")
            }
            print("🔐 [ContentView] 即将重新渲染UI")
            
            // 强制触发UI更新
            DispatchQueue.main.async {
                print("🔄 [ContentView] 强制触发UI更新")
            }
        }
        .onAppear {
            print("👁️ [ContentView] ContentView出现")
            print("🔐 [ContentView] 初始认证状态: \(authManager.isAuthenticated)")
            print("⏳ [ContentView] 初始加载状态: \(isLoading)")
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var authManager: AuthViewModel
    @EnvironmentObject var itemViewModel: ItemViewModel
    @EnvironmentObject var aiViewModel: AIViewModel
    @EnvironmentObject var orderImportViewModel: OrderImportViewModel
    @EnvironmentObject var notificationViewModel: NotificationViewModel
    @EnvironmentObject var locationViewModel: LocationViewModel
    @State private var selectedTab = 0
    @State private var previousTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 首页
            NavigationView {
                HomeView()
                    .environmentObject(itemViewModel)
                    .environmentObject(authManager)
                    .navigationBarHidden(true)
            }
            .tabItem {
                TabItemView(
                    icon: "house",
                    selectedIcon: "house.fill",
                    title: "首页",
                    isSelected: selectedTab == 0
                )
                .onTapGesture {
                    HapticFeedback.light()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = 0
                    }
                }
                .microInteraction(.bounce, trigger: selectedTab == 0)
            }
            .tag(0)
            
            // 物品
            NavigationView {
                ItemListView()
                    .environmentObject(itemViewModel)
                    .navigationBarHidden(true)
            }
            .tabItem {
                TabItemView(
                    icon: "cube",
                    selectedIcon: "cube.fill",
                    title: "物品",
                    isSelected: selectedTab == 1
                )
            }
            .tag(1)
            
            // 添加物品
            NavigationView {
                AddItemView()
                    .environmentObject(aiViewModel)
                    .environmentObject(itemViewModel)
                    .navigationBarHidden(true)
            }
            .tabItem {
                TabItemView(
                    icon: "plus.circle",
                    selectedIcon: "plus.circle.fill",
                    title: "添加",
                    isSelected: selectedTab == 2
                )
            }
            .tag(2)
            
            // 统计分析
            NavigationView {
                StatisticsView()
                    .environmentObject(itemViewModel)
                    .navigationBarHidden(true)
            }
            .tabItem {
                TabItemView(
                    icon: "chart.bar",
                    selectedIcon: "chart.bar.fill",
                    title: "统计分析",
                    isSelected: selectedTab == 3
                )
            }
            .tag(3)
            
            // 我的
            NavigationView {
                SettingsView()
                    .environmentObject(authManager)
                    .environmentObject(notificationViewModel)
                    .environmentObject(locationViewModel)
                    .navigationBarHidden(true)
            }
            .tabItem {
                TabItemView(
                    icon: "person.circle",
                    selectedIcon: "person.circle.fill",
                    title: "我的",
                    isSelected: selectedTab == 4
                )
            }
            .tag(4)
        }
        .accentColor(AppColors.primary)
        .background(AppColors.background)
        .onChange(of: selectedTab, initial: false) { oldValue, newValue in
            // 添加触觉反馈
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
            
            previousTab = newValue
        }
        .microInteraction(.bounce, trigger: selectedTab != previousTab)
    }
}

// MARK: - Supporting Views

struct SplashScreenView: View {
    @ObservedObject var authManager: AuthViewModel
    let onLoadingComplete: () -> Void
    @State private var isLoading = true
    @State private var hasInitialized = false
    @State private var timeoutTimer: Timer?
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.purple]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Logo
                Image(systemName: "cube.box")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
                
                Text("TUN")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("智能化分拣")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.8))
                
                // 加载动画
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                }
            }
        }
        .onAppear {
            print("🚀 [SplashScreenView] 启动页面出现")
            startInitialization()
        }
        .onChange(of: authManager.isAuthenticated, initial: false) { oldValue, newValue in
            print("🔐 [SplashScreenView] 认证状态变化: \(authManager.isAuthenticated)")
            handleAuthStateChange()
        }
        .onDisappear {
            timeoutTimer?.invalidate()
        }
    }
    
    private func startInitialization() {
        print("🚀 [ContentView] 开始初始化")
        print("🔍 [SplashScreenView] 开始初始化")
        print("🔐 [ContentView] 当前认证状态: \(authManager.isAuthenticated)")
        
        // 设置超时机制，防止无限等待
        timeoutTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: false) { _ in
            print("⚠️ [SplashScreenView] 初始化超时，强制结束加载")
            finishLoading()
        }
        
        // 短暂延时让TokenManager完成初始化
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            print("✅ [ContentView] 初始化完成，准备显示主界面")
            print("🔐 [ContentView] 最终认证状态: \(self.authManager.isAuthenticated)")
            hasInitialized = true
            print("🔍 [SplashScreenView] 初始化完成，当前认证状态: \(authManager.isAuthenticated)")
            
            // 触发测试登录
            print("🧪 [SplashScreenView] 开始执行测试登录")
            Task {
                await authManager.testLogin()
            }
            
            handleAuthStateChange()
        }
    }
    
    private func handleAuthStateChange() {
        guard hasInitialized else {
            print("🔍 [SplashScreenView] 等待初始化完成...")
            return
        }
        
        print("🔄 [ContentView] 认证状态变化处理开始")
        print("🔐 [ContentView] 新的认证状态: \(authManager.isAuthenticated)")
        print("🏠 [ContentView] 当前hasInitialized: \(hasInitialized)")
        print("🔍 [SplashScreenView] 处理认证状态变化: \(authManager.isAuthenticated)")
        
        if authManager.isAuthenticated {
            print("✅ [ContentView] 用户已登录，准备跳转到主界面")
            print("🎉 [ContentView] 将显示MainTabView")
        } else {
            print("❌ [ContentView] 用户未登录，显示登录界面")
            print("🔐 [ContentView] 将显示LoginView")
        }
        
        print("🔄 [ContentView] 认证状态变化处理完成")
        
        // 显示启动画面至少1秒，然后根据认证状态结束加载
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            finishLoading()
        }
    }
    
    private func finishLoading() {
        timeoutTimer?.invalidate()
        withAnimation(.easeInOut(duration: 0.5)) {
            isLoading = false
        }
        print("✅ [SplashScreenView] 启动页面加载完成，认证状态: \(authManager.isAuthenticated)")
        onLoadingComplete()
    }
}

struct TabItemView: View {
    let icon: String
    let selectedIcon: String
    let title: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            Image(systemName: isSelected ? selectedIcon : icon)
                .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? AppColors.primary : AppColors.textTertiary)
            
            Text(title)
                .font(AppFonts.caption1(isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? AppColors.primary : AppColors.textTertiary)
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        .microInteraction(.bounce, trigger: isSelected)
    }
}



struct QuickStatsCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(color.opacity(0.1))
                )
            
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text(value)
                    .font(AppFonts.title2().weight(.bold))
                    .foregroundColor(AppColors.textPrimary)
                
                Text(title)
                    .font(AppFonts.subheadline().weight(.medium))
                    .foregroundColor(AppColors.textSecondary)
            }
            
            Spacer()
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                .fill(AppColors.surface)
                .shadow(
                    color: AppColors.shadow.opacity(0.08),
                    radius: 8,
                    x: 0,
                    y: 4
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppCornerRadius.medium)
                .stroke(AppColors.border, lineWidth: 1)
        )
        .microInteraction(.scale, trigger: false)
        .onTapGesture {
            HapticFeedback.light()
        }
    }
}



#Preview {
    ContentView()
}

#Preview("Splash Screen") {
    SplashScreenView(authManager: AuthViewModel(), onLoadingComplete: {})
}

#Preview("Home View") {
    NavigationView {
        HomeView()
            .environmentObject(ItemViewModel())
            .environmentObject(AIViewModel())
            .environmentObject(OrderImportViewModel())
    }
}
