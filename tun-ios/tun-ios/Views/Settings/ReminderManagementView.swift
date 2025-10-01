//
//  ReminderManagementView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI

struct ReminderManagementView: View {
    @StateObject private var notificationViewModel = NotificationViewModel()
    @State private var showingAddReminderSheet = false
    @State private var showingSmartSuggestions = true
    @State private var reminderRules: [ReminderRule] = [
        ReminderRule(
            id: "expiry_reminder",
            type: .expiry,
            title: "到期提醒",
            description: "提前 7 天提醒 · 09:00",
            isEnabled: true,
            daysBeforeExpiry: 7,
            reminderTime: "09:00"
        ),
        ReminderRule(
            id: "restock_reminder",
            type: .restock,
            title: "补货提醒",
            description: "剩余可用天数 ≤ 3天 · 09:00",
            isEnabled: true,
            daysBeforeExpiry: 3,
            reminderTime: "09:00"
        )
    ]
    
    var body: some View {
        ZStack {
            // 浅灰色渐变背景
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.97, green: 0.98, blue: 0.99), // #f8fafc
                    Color(red: 0.94, green: 0.96, blue: 1.0, opacity: 0.3) // #eff6ff4d
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
                    // 通知设置卡片
                    notificationSettingsCard
                    
                    // 提醒规则卡片
                    reminderRulesCard
                    
                    // 智能建议卡片
                    if showingSmartSuggestions {
                        smartSuggestionsCard
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
        }
        .navigationTitle("提醒管理")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(false)
        .sheet(isPresented: $showingAddReminderSheet) {
            AddReminderRuleView(reminderRules: $reminderRules)
        }
    }
    
    // MARK: - 通知设置卡片
    private var notificationSettingsCard: some View {
        HStack {
            // 左侧图标和文本
            HStack(spacing: 12) {
                // 蓝色图标背景
                ZStack {
                    Circle()
                        .fill(Color(red: 0.94, green: 0.96, blue: 1.0)) // #eff6ff
                        .frame(width: 40, height: 40)
                        .overlay(
                            Circle()
                                .stroke(Color(red: 0.86, green: 0.92, blue: 1.0), lineWidth: 1) // #dbeafe
                        )
                    
                    Image(systemName: "bell.fill")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color(red: 0.23, green: 0.51, blue: 0.96)) // #3b82f6
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    Text("通知设置")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    
                    Text("控制是否收提醒通知")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                }
            }
            
            Spacer()
            
            // 右侧开关
            Toggle("", isOn: Binding(
                get: { notificationViewModel.settings.isEnabled },
                set: { newValue in
                    var newSettings = notificationViewModel.settings
                    newSettings.isEnabled = newValue
                    notificationViewModel.updateSettings(newSettings)
                }
            ))
            .toggleStyle(CustomToggleStyle())
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
    }
    
    // MARK: - 提醒规则卡片
    private var reminderRulesCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 卡片头部
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("提醒规则")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    
                    Text("管理不同类型的提醒设置")
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                }
                
                Spacer()
                
                Button(action: {
                    showingAddReminderSheet = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                        
                        Text("添加规则")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(.horizontal, 15)
            .padding(.top, 15)
            .padding(.bottom, 40)
            
            // 提醒规则列表
            VStack(spacing: 12) {
                ForEach(reminderRules) { rule in
                    reminderRuleRow(rule)
                }
            }
            .padding(.horizontal, 15)
            .padding(.bottom, 15)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
    }
    
    // MARK: - 提醒规则行
    private func reminderRuleRow(_ rule: ReminderRule) -> some View {
        HStack {
            // 左侧状态指示器和内容
            HStack(spacing: 12) {
                // 绿色圆点
                Circle()
                    .fill(Color(red: 0.0, green: 0.79, blue: 0.31)) // #00c950
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: 0) {
                    Text(rule.title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    
                    Text(rule.description)
                        .font(.system(size: 14))
                        .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                        .padding(.top, 1)
                }
            }
            
            Spacer()
            
            // 右侧控制按钮
            HStack(spacing: 8) {
                // 开关
                Toggle("", isOn: Binding(
                    get: { rule.isEnabled },
                    set: { newValue in
                        if let index = reminderRules.firstIndex(where: { $0.id == rule.id }) {
                            reminderRules[index].isEnabled = newValue
                        }
                    }
                ))
                .toggleStyle(CustomToggleStyle())
                
                // 删除按钮
                Button(action: {
                    deleteReminderRule(rule)
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color(red: 0.38, green: 0.46, blue: 0.56)) // #62748e
                        .frame(width: 32, height: 32)
                        .background(Color.clear)
                        .clipShape(Circle())
                }
            }
        }
        .padding(16)
        .background(Color.clear)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e2e8f0
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    // MARK: - 智能建议卡片
    private var smartSuggestionsCard: some View {
        HStack(alignment: .top, spacing: 12) {
            // 左侧图标
            ZStack {
                Circle()
                    .fill(Color(red: 0.95, green: 0.91, blue: 1.0)) // #f3e8ff
                    .frame(width: 32, height: 32)
                
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.35, green: 0.09, blue: 0.55)) // #59168b
            }
            
            // 中间内容
            VStack(alignment: .leading, spacing: 8) {
                Text("智能建议")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.35, green: 0.09, blue: 0.55)) // #59168b
                
                VStack(alignment: .leading, spacing: 8) {
                    suggestionItem("食品类物品建议设置3-7天的到期提醒")
                    suggestionItem("护肤品可以设置使用提醒，避免忘记护肤")
                    suggestionItem("药品建议设置较长的到期提醒时间")
                    suggestionItem("日用品可以设置补货提醒，避免用完没有备用")
                }
            }
            
            // 右侧关闭按钮
            Button(action: {
                showingSmartSuggestions = false
            }) {
                Text("✕")
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 0.76, green: 0.48, blue: 1.0)) // #c27aff
            }
        }
        .padding(16)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.98, green: 0.96, blue: 1.0), // #faf5ff
                    Color(red: 0.94, green: 0.96, blue: 1.0) // #eff6ff
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.91, blue: 1.0), lineWidth: 1) // #f3e8ff
        )
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
    }
    
    // MARK: - 建议项
    private func suggestionItem(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(Color(red: 0.76, green: 0.48, blue: 1.0)) // #c27aff
                .frame(width: 4, height: 4)
                .padding(.top, 8)
            
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.43, green: 0.07, blue: 0.69)) // #6e11b0
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    
    // MARK: - 方法
    private func deleteReminderRule(_ rule: ReminderRule) {
        reminderRules.removeAll { $0.id == rule.id }
    }
}

// MARK: - 自定义开关样式
struct CustomToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(configuration.isOn ? Color(red: 0.23, green: 0.51, blue: 0.96) : Color.gray.opacity(0.3))
                .frame(width: 32, height: 18)
                .overlay(
                    Circle()
                        .fill(Color.white)
                        .frame(width: 16, height: 16)
                        .offset(x: configuration.isOn ? 6 : -6)
                        .animation(.easeInOut(duration: 0.2), value: configuration.isOn)
                )
                .onTapGesture {
                    configuration.isOn.toggle()
                }
        }
    }
}

// MARK: - 提醒规则数据模型
struct ReminderRule: Identifiable {
    let id: String
    let type: ReminderRuleType
    var title: String
    var description: String
    var isEnabled: Bool
    var daysBeforeExpiry: Int
    var reminderTime: String
}

enum ReminderRuleType {
    case expiry
    case restock
    case custom
}

// MARK: - 添加提醒规则视图
struct AddReminderRuleView: View {
    @Binding var reminderRules: [ReminderRule]
    @Environment(\.presentationMode) var presentationMode
    
    @State private var ruleType: ReminderRuleType = .expiry
    @State private var title = ""
    @State private var daysBeforeExpiry = 7
    @State private var reminderTime = "09:00"
    
    var body: some View {
        NavigationView {
            Form {
                Section("提醒类型") {
                    Picker("类型", selection: $ruleType) {
                        Text("到期提醒").tag(ReminderRuleType.expiry)
                        Text("补货提醒").tag(ReminderRuleType.restock)
                        Text("自定义").tag(ReminderRuleType.custom)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section("提醒设置") {
                    TextField("标题", text: $title)
                    
                    Stepper("提前 \(daysBeforeExpiry) 天", value: $daysBeforeExpiry, in: 1...30)
                    
                    DatePicker("提醒时间", selection: Binding(
                        get: {
                            let formatter = DateFormatter()
                            formatter.dateFormat = "HH:mm"
                            return formatter.date(from: reminderTime) ?? Date()
                        },
                        set: { newDate in
                            let formatter = DateFormatter()
                            formatter.dateFormat = "HH:mm"
                            reminderTime = formatter.string(from: newDate)
                        }
                    ), displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("添加提醒规则")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("保存") {
                    saveReminderRule()
                }
                .disabled(title.isEmpty)
            )
        }
    }
    
    private func saveReminderRule() {
        let newRule = ReminderRule(
            id: UUID().uuidString,
            type: ruleType,
            title: title.isEmpty ? (ruleType == .expiry ? "到期提醒" : "补货提醒") : title,
            description: "提前 \(daysBeforeExpiry) 天提醒 · \(reminderTime)",
            isEnabled: true,
            daysBeforeExpiry: daysBeforeExpiry,
            reminderTime: reminderTime
        )
        
        reminderRules.append(newRule)
        presentationMode.wrappedValue.dismiss()
    }
}

// MARK: - 预览
struct ReminderManagementView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ReminderManagementView()
        }
    }
}