//
//  StatisticsView.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import SwiftUI

struct StatisticsView: View {
    @EnvironmentObject var itemViewModel: ItemViewModel
    @State private var selectedTimeRange: String = "本月"
    
    var body: some View {
        ZStack {
            // 浅灰色渐变背景
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(red: 0.973, green: 0.980, blue: 0.988), location: 0.0), // #f8fafc
                    .init(color: Color(red: 0.937, green: 0.965, blue: 1.0).opacity(0.3), location: 1.0) // #eff6ff4d
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 顶部导航栏
                topNavigationBar
                
                // 主要内容
                ScrollView {
                    VStack(spacing: 24) {
                        // 两个统计卡片
                        statisticsCards
                        
                        // 分类占比卡片
                        categoryDistributionCard
                        
                        // 过期状态卡片
                        expiryStatusCard
                        
                        // 月度趋势卡片
                        monthlyTrendCard
                        
                        // 使用洞察卡片
                        usageInsightsCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 80)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            itemViewModel.loadItems()
        }
    }
    
    // MARK: - 顶部导航栏
    private var topNavigationBar: some View {
        VStack(spacing: 0) {
            HStack {
                Text("统计分析")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169)) // #0f172b
                
                Spacer()
                
                // 下拉选择器
                Menu {
                    Button("本周") { selectedTimeRange = "本周" }
                    Button("本月") { selectedTimeRange = "本月" }
                    Button("本年") { selectedTimeRange = "本年" }
                } label: {
                    HStack(spacing: 4) {
                        Text(selectedTimeRange)
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color(red: 0.886, green: 0.910, blue: 0.941), lineWidth: 1) // #e2e8f0
                    )
                    .cornerRadius(20)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(red: 0.886, green: 0.910, blue: 0.941)), // #e2e8f0
                alignment: .bottom
            )
        }
    }
    
    // MARK: - 统计卡片
    private var statisticsCards: some View {
        HStack(spacing: 12) {
            // 物品总数卡片
            StatisticsCard(
                value: "156",
                subtitle: "物品总数",
                changeText: "+12%",
                changeColor: Color(red: 0.0, green: 0.651, blue: 0.243), // #00a63e
                valueColor: Color(red: 0.082, green: 0.365, blue: 0.988) // #155dfc
            )
            
            // 本月支出卡片
            StatisticsCard(
                value: "¥2,580",
                subtitle: "本月支出",
                changeText: "-8%",
                changeColor: Color(red: 0.984, green: 0.173, blue: 0.212), // #fb2c36
                valueColor: Color(red: 0.0, green: 0.651, blue: 0.243) // #00a63e
            )
        }
    }
    
    // MARK: - 分类占比卡片
    private var categoryDistributionCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 标题
            HStack {
                Text("分类占比")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169)) // #0f172b
                Spacer()
            }
            .padding(.horizontal, 23)
            .padding(.top, 23)
            .padding(.bottom, 40)
            
            // 分类列表
            VStack(spacing: 16) {
                CategoryRow(
                    color: Color(red: 0.169, green: 0.447, blue: 1.0), // #2b7fff
                    name: "食物",
                    percentage: "45%",
                    progress: 0.45
                )
                
                CategoryRow(
                    color: Color(red: 0.0, green: 0.788, blue: 0.314), // #00c950
                    name: "日用品",
                    percentage: "30%",
                    progress: 0.30
                )
                
                CategoryRow(
                    color: Color(red: 0.996, green: 0.604, blue: 0.0), // #fe9a00
                    name: "衣服",
                    percentage: "15%",
                    progress: 0.15
                )
                
                CategoryRow(
                    color: Color(red: 0.384, green: 0.455, blue: 0.557), // #62748e
                    name: "其他",
                    percentage: "10%",
                    progress: 0.10
                )
            }
            .padding(.horizontal, 23)
            .padding(.bottom, 23)
        }
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.945, green: 0.961, blue: 0.976), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - 过期状态卡片
    private var expiryStatusCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 标题
            HStack {
                Text("过期状态")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169)) // #0f172b
                Spacer()
            }
            .padding(.horizontal, 23)
            .padding(.top, 23)
            .padding(.bottom, 40)
            
            // 状态统计
            HStack(spacing: 0) {
                // 正常
                ExpiryStatusItem(
                    iconColor: Color(red: 0.0, green: 0.651, blue: 0.243), // #00a63e
                    backgroundColor: Color(red: 0.941, green: 0.992, blue: 0.957), // #f0fdf4
                    borderColor: Color(red: 0.863, green: 0.988, blue: 0.906), // #dcfce7
                    value: "142",
                    label: "正常",
                    iconName: "checkmark"
                )
                
                Spacer()
                
                // 即将过期
                ExpiryStatusItem(
                    iconColor: Color(red: 0.882, green: 0.443, blue: 0.0), // #e17100
                    backgroundColor: Color(red: 1.0, green: 0.984, blue: 0.922), // #fffbeb
                    borderColor: Color(red: 0.996, green: 0.953, blue: 0.776), // #fef3c6
                    value: "12",
                    label: "即将过期",
                    iconName: "clock"
                )
                
                Spacer()
                
                // 已过期
                ExpiryStatusItem(
                    iconColor: Color(red: 0.984, green: 0.173, blue: 0.212), // #fb2c36
                    backgroundColor: Color(red: 0.996, green: 0.949, blue: 0.949), // #fef2f2
                    borderColor: Color(red: 1.0, green: 0.886, blue: 0.886), // #ffe2e2
                    value: "2",
                    label: "已过期",
                    iconName: "xmark"
                )
            }
            .padding(.horizontal, 23)
            .padding(.bottom, 23)
        }
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.945, green: 0.961, blue: 0.976), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - 月度趋势卡片
    private var monthlyTrendCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 标题
            HStack {
                Text("月度趋势")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169)) // #0f172b
                Spacer()
            }
            .padding(.horizontal, 23)
            .padding(.top, 23)
            .padding(.bottom, 40)
            
            // 趋势项目
            VStack(spacing: 16) {
                TrendRow(
                    name: "添加物品",
                    percentage: "75%",
                    progress: 0.75,
                    color: Color(red: 0.232, green: 0.510, blue: 0.963) // #3b82f6
                )
                
                TrendRow(
                    name: "使用完成",
                    percentage: "60%",
                    progress: 0.60,
                    color: Color(red: 0.0, green: 0.788, blue: 0.314) // #00c950
                )
                
                TrendRow(
                    name: "过期浪费",
                    percentage: "20%",
                    progress: 0.20,
                    color: Color(red: 0.984, green: 0.173, blue: 0.212) // #fb2c36
                )
            }
            .padding(.horizontal, 23)
            .padding(.bottom, 23)
        }
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.945, green: 0.961, blue: 0.976), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - 使用洞察卡片
    private var usageInsightsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 标题
            HStack {
                Text("使用洞察")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169)) // #0f172b
                Spacer()
            }
            .padding(.horizontal, 23)
            .padding(.top, 23)
            .padding(.bottom, 40)
            
            // 洞察内容
            VStack(spacing: 16) {
                InsightRow(
                    title: "节约成效",
                    content: "本月减少食物浪费 15%，节约 ¥200",
                    backgroundColor: Color(red: 0.929, green: 0.949, blue: 1.0) // #edf4ff
                )
                
                InsightRow(
                    title: "购买建议",
                    content: "牛奶消耗较快，建议适量增加采购",
                    backgroundColor: Color(red: 0.941, green: 0.992, blue: 0.957) // #f0fdf4
                )
            }
            .padding(.horizontal, 23)
            .padding(.bottom, 23)
        }
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.945, green: 0.961, blue: 0.976), lineWidth: 1) // #f1f5f9
        )
    }
}

// MARK: - 支持组件

struct StatisticsCard: View {
    let value: String
    let subtitle: String
    let changeText: String
    let changeColor: Color
    let valueColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            // 数值
            HStack {
                Text(value)
                    .font(.system(size: 30, weight: .medium))
                    .foregroundColor(valueColor)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            // 底部信息
            VStack(spacing: 4) {
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.384, green: 0.455, blue: 0.557)) // #62748e
                    .frame(maxWidth: .infinity, alignment: .center)
                
                HStack(spacing: 4) {
                    Image(systemName: changeText.hasPrefix("+") ? "arrow.up" : "arrow.down")
                        .font(.system(size: 12))
                        .foregroundColor(changeColor)
                    
                    Text(changeText)
                        .font(.system(size: 12))
                        .foregroundColor(changeColor)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(.top, 15)
        .padding(.leading, 15)
        .padding(.trailing, 15)
        .padding(.bottom, 15)
        .frame(width: 172, height: 165)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.945, green: 0.961, blue: 0.976), lineWidth: 1) // #f1f5f9
        )
    }
}

struct CategoryRow: View {
    let color: Color
    let name: String
    let percentage: String
    let progress: Double
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                HStack(spacing: 8) {
                    Circle()
                        .fill(color)
                        .frame(width: 12, height: 12)
                    
                    Text(name)
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.314, green: 0.255, blue: 0.345)) // #314158
                }
                
                Spacer()
                
                Text(percentage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.271, green: 0.333, blue: 0.424)) // #45556c
            }
            
            // 进度条
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(red: 0.232, green: 0.510, blue: 0.963).opacity(0.2)) // #3b82f633
                        .cornerRadius(19208400)
                    
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * progress)
                        .cornerRadius(19208400)
                }
            }
            .frame(height: 8)
        }
    }
}

struct ExpiryStatusItem: View {
    let iconColor: Color
    let backgroundColor: Color
    let borderColor: Color
    let value: String
    let label: String
    let iconName: String
    
    var body: some View {
        VStack(spacing: 8) {
            // 图标圆圈
            ZStack {
                Circle()
                    .fill(backgroundColor)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle()
                            .stroke(borderColor, lineWidth: 1)
                    )
                
                Image(systemName: iconName)
                    .font(.system(size: 20))
                    .foregroundColor(iconColor)
            }
            
            // 数值
            Text(value)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(iconColor)
            
            // 标签
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(red: 0.384, green: 0.455, blue: 0.557)) // #62748e
        }
    }
}

struct TrendRow: View {
    let name: String
    let percentage: String
    let progress: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(name)
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.314, green: 0.255, blue: 0.345)) // #314158
                
                Spacer()
                
                Text(percentage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(red: 0.271, green: 0.333, blue: 0.424)) // #45556c
            }
            
            // 进度条
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(red: 0.232, green: 0.510, blue: 0.963).opacity(0.2)) // #3b82f633
                        .cornerRadius(19208400)
                    
                    Rectangle()
                        .fill(color)
                        .frame(width: geometry.size.width * progress)
                        .cornerRadius(19208400)
                }
            }
            .frame(height: 8)
        }
    }
}

struct InsightRow: View {
    let title: String
    let content: String
    let backgroundColor: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.059, green: 0.090, blue: 0.169)) // #0f172b
            
            Text(content)
                .font(.system(size: 12))
                .foregroundColor(Color(red: 0.384, green: 0.455, blue: 0.557)) // #62748e
                .lineLimit(nil)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(backgroundColor)
        .cornerRadius(12)
    }
}

#Preview {
    StatisticsView()
        .environmentObject(ItemViewModel())
}