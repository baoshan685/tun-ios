//
//  HomeView.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import SwiftUI
import Foundation

/// 首页视图 - 根据Figma设计重构
/// "我的家" - 智能物品管理应用首页
struct HomeView: View {
    @EnvironmentObject var itemViewModel: ItemViewModel
    @EnvironmentObject var aiViewModel: AIViewModel
    @EnvironmentObject var orderImportViewModel: OrderImportViewModel
    
    @State private var showingNotifications = false
    @State private var refreshing = false
    @State private var isRefreshing = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 渐变背景
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.97, green: 0.98, blue: 0.99), // #f8fafc
                        Color(red: 0.94, green: 0.96, blue: 1.0, opacity: 0.3) // #eff6ff4d
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 主要内容
                    ScrollView {
                        VStack(spacing: 24) {
                            // 顶部标题区域
                            headerSection
                            
                            // 统计卡片区域
                            statisticsSection
                            
                            // 今日提醒区域
                            todayRemindersSection
                            
                            // 快速操作区域
                            quickActionsSection
                            
                            // 底部间距
                            Spacer(minLength: 100)
                        }
                        .padding(.horizontal, 24)
                    }
                }
            }
        }
        .refreshable {
            await refreshData()
        }
        .navigationBarHidden(true)
    }
    

    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("我的家")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                
                Text("智能管理你的物品")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
            }
            
            Spacer()
            
            // 用户头像按钮
            Button(action: {
                // 用户头像点击事件
            }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.17, green: 0.5, blue: 1.0), // #2b7fff
                                    Color(red: 0.6, green: 0.06, blue: 0.98) // #9810fa
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    
                    Image(systemName: "person.fill")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.horizontal, 0)
        .padding(.vertical, 32)
        .background(
            Color.white.opacity(0.9)
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 1),
                    alignment: .bottom
                )
        )
    }
    
    // MARK: - Statistics Section
    
    private var statisticsSection: some View {
        HStack(spacing: 0) {
            // 总物品
            VStack(spacing: 8) {
                Text("157")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(Color(red: 0.17, green: 0.5, blue: 1.0)) // 蓝色 #2b7fff
                
                Text("总物品")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
            }
            .frame(maxWidth: .infinity)
            
            // 即将过期
            VStack(spacing: 8) {
                Text("3")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.41, blue: 0.0)) // 橙色 #ff6900
                
                Text("即将过期")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
            }
            .frame(maxWidth: .infinity)
            
            // 库存不足
            VStack(spacing: 8) {
                Text("2")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.13, blue: 0.34)) // 红色 #ff2056
                
                Text("库存不足")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 56)
        .padding(.vertical, 32)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.9))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: 20)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 8)
        )
    }
    
    // MARK: - Today Reminders Section
    
    private var todayRemindersSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            // 标题行
            HStack {
                Text("今日提醒")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                
                Spacer()
                
                Button(action: {
                    // 查看全部提醒
                }) {
                    Text("查看全部")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(red: 0.94, green: 0.96, blue: 1.0)) // #eff6ff
                        )
                }
            }
            
            // 提醒卡片
            VStack(spacing: 16) {
                // 牛奶即将过期卡片
                HStack(spacing: 16) {
                    // 图标
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 1.0, green: 0.54, blue: 0.02), // #ff8904
                                        Color(red: 1.0, green: 0.6, blue: 0.0) // #fe9a00
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 48, height: 48)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 4)
                            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 2)
                        
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    // 内容
                    VStack(alignment: .leading, spacing: 4) {
                        Text("牛奶即将过期")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                        
                        Text("明天到期，请尽快食用")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    }
                    
                    Spacer()
                    
                    // 操作按钮
                    Button(action: {
                        // 处理操作
                    }) {
                        Text("已处理")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 1.0, green: 0.41, blue: 0.0), // #ff6900
                                        Color(red: 0.88, green: 0.44, blue: 0.0) // #e17100
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 32))
                            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                            .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    }
                }
                .padding(.horizontal, 19)
                .padding(.vertical, 23)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 1.0, green: 0.97, blue: 0.93), // #fff7ed
                            Color(red: 1.0, green: 0.98, blue: 0.92) // #fffbeb
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 32)
                        .stroke(Color(red: 1.0, green: 0.84, blue: 0.65, opacity: 0.5), lineWidth: 1) // #ffd6a780
                )
                .clipShape(RoundedRectangle(cornerRadius: 32))
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                
                // 洗发水库存不足卡片
                HStack(spacing: 16) {
                    // 图标
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.17, green: 0.5, blue: 1.0), // #2b7fff
                                        Color(red: 0.31, green: 0.22, blue: 0.96) // #4f39f6
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 48, height: 48)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 4)
                            .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 2)
                        
                        Image(systemName: "cube.box.fill")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    // 内容
                    VStack(alignment: .leading, spacing: 4) {
                        Text("洗发水库存不足")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                        
                        Text("仅剩1瓶，建议补货")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    }
                    
                    Spacer()
                    
                    // 操作按钮
                    Button(action: {
                        // 补货操作
                    }) {
                        Text("已补货")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.08, green: 0.36, blue: 0.99), // #155dfc
                                        Color(red: 0.31, green: 0.22, blue: 0.96) // #4f39f6
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 32))
                            .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                            .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    }
                }
                .padding(.horizontal, 19)
                .padding(.vertical, 23)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.94, green: 0.96, blue: 1.0), // #eff6ff
                            Color(red: 0.93, green: 0.95, blue: 1.0) // #eef2ff
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 32)
                        .stroke(Color(red: 0.75, green: 0.86, blue: 1.0, opacity: 0.5), lineWidth: 1) // #bedbff80
                )
                .clipShape(RoundedRectangle(cornerRadius: 32))
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
            }
        }
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 24) {
            // 标题
            Text("快速操作")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
            
            // 2x2 网格布局
            VStack(spacing: 16) {
                // 第一行
                HStack(spacing: 16) {
                    // 拍照添加 - 主要按钮（蓝色渐变）
                    Button {
                        // 拍照添加功能
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 32, weight: .medium))
                                .foregroundColor(.white)
                            
                            Text("拍照添加")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .frame(height: 120)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.31, green: 0.22, blue: 0.96), // #4f39f6
                                    Color(red: 0.17, green: 0.5, blue: 1.0) // #2b7fff
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 32))
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    }
                    
                    // 订单录入 - 白色背景
                    Button {
                        // 订单录入功能
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text.fill")
                                .font(.system(size: 32, weight: .medium))
                                .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                            
                            Text("订单录入")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .frame(height: 120)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 32)
                                .stroke(Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e3e8f0
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 32))
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    }
                }
                
                // 第二行
                HStack(spacing: 16) {
                    // 搜索物品 - 白色背景
                    Button {
                        // 搜索物品功能
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 32, weight: .medium))
                                .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                            
                            Text("搜索物品")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .frame(height: 120)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 32)
                                .stroke(Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e3e8f0
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 32))
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    }
                    
                    // 位置管理 - 白色背景
                    Button {
                        // 位置管理功能
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 32, weight: .medium))
                                .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                            
                            Text("位置管理")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .frame(height: 120)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 32)
                                .stroke(Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e3e8f0
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 32))
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 10)
                        .shadow(color: Color.black.opacity(0.1), radius: 6, x: 0, y: 4)
                    }
                }
            }
        }
    }
    


    
    // MARK: - Methods
    
    private func refreshData() async {
        // 模拟数据刷新
        try? await Task.sleep(nanoseconds: 1_000_000_000)
    }
}

// MARK: - Supporting Data Models
struct ReminderData: Identifiable {
    let id: String
    let type: ReminderType
    let title: String
    let message: String
    let priority: ReminderPriority
    let createdAt: Date
}

enum ReminderType {
    case lowStock
    case expiringSoon
    case maintenanceRequired
    case orderPending
}

enum ReminderPriority {
    case urgent
    case high
    case medium
    case low
}

// MARK: - Preview

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        HomeView()
    }
}