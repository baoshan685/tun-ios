//
//  SettingsView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI
import UniformTypeIdentifiers
import WebKit

struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var itemViewModel: ItemViewModel
    @EnvironmentObject var locationViewModel: LocationViewModel
    @EnvironmentObject var notificationViewModel: NotificationViewModel
    
    @State private var showingLogoutAlert = false
    @State private var showingEditProfile = false
    @State private var showingLocationManagement = false
    @State private var showingNotificationSettings = false
    @State private var showingAppSettings = false
    @State private var showingHelpCenter = false
    @State private var showingPrivacySettings = false
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color(red: 0.97, green: 0.98, blue: 0.99), location: 0.0),
                    .init(color: Color(red: 0.94, green: 0.96, blue: 1.0).opacity(0.3), location: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 16) {
                    // 用户信息卡片
                    userInfoCard
                    
                    // 功能菜单列表
                    menuList
                    
                    // 底部应用信息
                    appInfoCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
            }
        }
        .navigationBarHidden(true)
        .overlay(
            // 顶部导航栏
            VStack {
                topNavigationBar
                Spacer()
            }
        )
        .alert("确认退出登录", isPresented: $showingLogoutAlert) {
            Button("取消", role: .cancel) { }
            Button("退出", role: .destructive) {
                authViewModel.logout()
            }
        } message: {
            Text("您确定要退出登录吗？")
        }
        .sheet(isPresented: $showingEditProfile) {
            editProfileView
        }
        .sheet(isPresented: $showingLocationManagement) {
            locationManagementView
        }
        .sheet(isPresented: $showingNotificationSettings) {
            notificationSettingsView
        }
        .sheet(isPresented: $showingAppSettings) {
            appSettingsView
        }
        .sheet(isPresented: $showingHelpCenter) {
            helpCenterView
        }
        .sheet(isPresented: $showingPrivacySettings) {
            privacySettingsView
        }
    }
    
    // MARK: - 顶部导航栏
    private var topNavigationBar: some View {
        HStack {
            Text("我的")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17))
            
            Spacer()
            
            Button(action: {
                showingAppSettings = true
            }) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(
            Color.white
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(red: 0.89, green: 0.91, blue: 0.94))
                        .offset(y: 30)
                )
        )
    }
    
    // MARK: - 用户信息卡片
    private var userInfoCard: some View {
        VStack(spacing: 0) {
            // 用户基本信息
            HStack(spacing: 16) {
                // 用户头像
                ZStack {
                    Circle()
                        .fill(Color(red: 0.94, green: 0.96, blue: 1.0))
                        .frame(width: 64, height: 64)
                        .overlay(
                            Circle()
                                .stroke(Color(red: 0.86, green: 0.92, blue: 0.99), lineWidth: 1)
                        )
                    
                    Image(systemName: "person.fill")
                        .font(.system(size: 32))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99))
                }
                
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("张三")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17))
                        
                        Text("zhang@example.com")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.38, green: 0.45, blue: 0.56))
                    }
                    
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(red: 0.0, green: 0.79, blue: 0.31))
                            .frame(width: 8, height: 8)
                        
                        Text("在线")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(red: 0.0, green: 0.65, blue: 0.24))
                    }
                    .padding(.top, 24)
                }
                
                Spacer()
                
                Button(action: {
                    showingEditProfile = true
                }) {
                    Image(systemName: "pencil")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17))
                }
            }
            .padding(.horizontal, 23)
            .padding(.top, 23)
            
            // 统计数据行
            HStack {
                statisticItem(value: "\(itemViewModel.items.count)", label: "总物品")
                
                Spacer()
                
                statisticItem(value: "85%", label: "利用率")
                
                Spacer()
                
                statisticItem(value: "\(itemViewModel.expiringItems.count + itemViewModel.lowStockItems.count)", label: "提醒")
            }
            .padding(.horizontal, 23)
            .padding(.top, 40)
            .padding(.bottom, 23)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(red: 0.95, green: 0.96, blue: 0.97))
                    .offset(y: -40)
            )
        }
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .padding(.top, 61)
    }
    
    private func statisticItem(value: String, label: String) -> some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99))
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(red: 0.38, green: 0.45, blue: 0.56))
        }
    }
    
    // MARK: - 功能菜单列表
    private var menuList: some View {
        VStack(spacing: 0) {
            menuItem(
                icon: "person.crop.circle",
                title: "编辑资料",
                subtitle: "修改个人信息",
                action: { showingEditProfile = true }
            )
            
            menuItem(
                icon: "location",
                title: "位置管理",
                subtitle: "管理存放位置",
                action: { showingLocationManagement = true }
            )
            
            menuItem(
                icon: "bell",
                title: "提醒管理",
                subtitle: "管理提醒规则设置",
                action: { showingNotificationSettings = true }
            )
            
            menuItem(
                icon: "gearshape",
                title: "应用设置",
                subtitle: "偏好和配置",
                action: { showingAppSettings = true }
            )
            
            menuItem(
                icon: "questionmark.circle",
                title: "帮助中心",
                subtitle: "常见问题和支持",
                action: { showingHelpCenter = true }
            )
            
            menuItem(
                icon: "lock.shield",
                title: "隐私设置",
                subtitle: "数据和隐私管理",
                action: { showingPrivacySettings = true }
            )
            
            menuItem(
                icon: "rectangle.portrait.and.arrow.right",
                title: "退出登录",
                subtitle: nil,
                titleColor: Color.red,
                action: { showingLogoutAlert = true }
            )
        }
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
    }
    
    private func menuItem(
        icon: String,
        title: String,
        subtitle: String?,
        titleColor: Color = Color(red: 0.06, green: 0.09, blue: 0.17),
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.38, green: 0.45, blue: 0.56))
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(titleColor)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.38, green: 0.45, blue: 0.56))
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.78, green: 0.82, blue: 0.87))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - 底部应用信息
    private var appInfoCard: some View {
        VStack(spacing: 8) {
            Text("家庭物品管理")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17))
            
            Text("版本 1.0.0")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.38, green: 0.45, blue: 0.56))
            
            Text("© 2024 Family Manager")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.38, green: 0.45, blue: 0.56))
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 1.5, x: 0, y: 1)
        .padding(.bottom, 20)
    }
    
    // MARK: - Sheet Views
    private var editProfileView: some View {
        NavigationView {
            VStack {
                Text("编辑资料功能开发中...")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("编辑资料")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("完成") {
                showingEditProfile = false
            })
        }
    }
    
    private var locationManagementView: some View {
        LocationManagementView()
            .environmentObject(locationViewModel)
    }
    
    private var notificationSettingsView: some View {
        ReminderManagementView()
    }
    
    private var appSettingsView: some View {
        NavigationView {
            VStack {
                Text("应用设置功能开发中...")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("应用设置")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("完成") {
                showingAppSettings = false
            })
        }
    }
    
    private var helpCenterView: some View {
        NavigationView {
            VStack {
                Text("帮助中心功能开发中...")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("帮助中心")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("完成") {
                showingHelpCenter = false
            })
        }
    }
    
    private var privacySettingsView: some View {
        NavigationView {
            VStack {
                Text("隐私设置功能开发中...")
                    .font(.title2)
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("隐私设置")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("完成") {
                showingPrivacySettings = false
            })
        }
    }
}

// MARK: - 子视图
struct CacheSettingsView: View {
    @State private var cacheSize = "125.6 MB"
    @State private var imageCacheSize = "89.2 MB"
    @State private var dataCacheSize = "36.4 MB"
    
    var body: some View {
        List {
            Section {
                HStack {
                    Text("图片缓存")
                    Spacer()
                    Text(imageCacheSize)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("数据缓存")
                    Spacer()
                    Text(dataCacheSize)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("总缓存大小")
                    Spacer()
                    Text(cacheSize)
                        .fontWeight(.semibold)
                }
            } header: {
                Text("缓存信息")
            }
            
            Section {
                Button("清除图片缓存") {
                    Task {
                        await clearImageCache()
                    }
                }
                .foregroundColor(.orange)
                
                Button("清除所有缓存") {
                    Task {
                        await clearAllCache()
                    }
                }
                .foregroundColor(.red)
            } header: {
                Text("缓存操作")
            }
        }
        .navigationTitle("缓存设置")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            Task {
                await calculateCacheSize()
            }
        }
    }
    
    @MainActor
    private func clearImageCache() async {
        do {
            let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
            let imageCacheURL = cacheDirectory.appendingPathComponent("ImageCache")
            if FileManager.default.fileExists(atPath: imageCacheURL.path) {
                try FileManager.default.removeItem(at: imageCacheURL)
            }
            
            // 清除URLCache中的图片缓存
            URLCache.shared.removeAllCachedResponses()
            
            imageCacheSize = "0 MB"
            await calculateCacheSize()
            print("图片缓存清除成功")
        } catch {
            print("清除图片缓存失败: \(error.localizedDescription)")
        }
    }
    
    @MainActor
    private func clearAllCache() async {
        do {
            // 清除URL缓存
            URLCache.shared.removeAllCachedResponses()
            
            // 清除图片缓存
            let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
            let imageCacheURL = cacheDirectory.appendingPathComponent("ImageCache")
            if FileManager.default.fileExists(atPath: imageCacheURL.path) {
                try FileManager.default.removeItem(at: imageCacheURL)
            }
            
            // 清除临时文件
            let tempDirectory = FileManager.default.temporaryDirectory
            let tempContents = try FileManager.default.contentsOfDirectory(at: tempDirectory, includingPropertiesForKeys: nil)
            for tempFile in tempContents {
                try? FileManager.default.removeItem(at: tempFile)
            }
            
            // 清除应用特定的缓存数据
            UserDefaults.standard.removeObject(forKey: "cached_items")
            UserDefaults.standard.removeObject(forKey: "cached_locations")
            UserDefaults.standard.removeObject(forKey: "cached_categories")
            
            imageCacheSize = "0 MB"
            dataCacheSize = "0 MB"
            cacheSize = "0 MB"
            print("所有缓存清除成功")
        } catch {
            print("清除缓存失败: \(error.localizedDescription)")
        }
    }
    
    private func calculateCacheSize() async {
        let cacheDirectory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let tempDirectory = FileManager.default.temporaryDirectory
        
        let imageCacheSizeBytes = directorySize(at: cacheDirectory.appendingPathComponent("ImageCache"))
        let tempSizeBytes = directorySize(at: tempDirectory)
        let urlCacheSizeBytes = URLCache.shared.currentDiskUsage
        
        let totalSizeBytes = imageCacheSizeBytes + tempSizeBytes + urlCacheSizeBytes
        
        await MainActor.run {
            self.imageCacheSize = ByteCountFormatter.string(fromByteCount: Int64(imageCacheSizeBytes + urlCacheSizeBytes), countStyle: .file)
            self.dataCacheSize = ByteCountFormatter.string(fromByteCount: Int64(tempSizeBytes), countStyle: .file)
            self.cacheSize = ByteCountFormatter.string(fromByteCount: Int64(totalSizeBytes), countStyle: .file)
        }
    }
    
    private func directorySize(at url: URL) -> Int {
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey], options: [.skipsHiddenFiles]) else {
            return 0
        }
        
        var totalSize = 0
        for case let fileURL as URL in enumerator {
            do {
                let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey])
                totalSize += resourceValues.fileSize ?? 0
            } catch {
                continue
            }
        }
        return totalSize
    }
}

struct PrivacySettingsView: View {
    @State private var analyticsEnabled = false
    @State private var crashReportingEnabled = true
    @State private var locationAccessEnabled = false
    
    var body: some View {
        List {
            Section {
                Toggle("数据分析", isOn: $analyticsEnabled)
                Toggle("崩溃报告", isOn: $crashReportingEnabled)
                Toggle("位置访问", isOn: $locationAccessEnabled)
            } header: {
                Text("隐私选项")
            } footer: {
                Text("这些设置帮助我们改进应用体验，您可以随时更改")
            }
        }
        .navigationTitle("隐私设置")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DataExportView: View {
    @State private var exportFormat = "JSON"
    @State private var includeImages = true
    @State private var isExporting = false
    @State private var exportMessage = ""
    @State private var showingShareSheet = false
    @State private var exportedFileURL: URL?
    
    var body: some View {
        List {
            Section {
                Picker("导出格式", selection: $exportFormat) {
                    Text("JSON").tag("JSON")
                    Text("CSV").tag("CSV")
                    Text("Excel").tag("Excel")
                }
                .pickerStyle(.segmented)
                
                Toggle("包含图片", isOn: $includeImages)
            } header: {
                Text("导出选项")
            }
            
            Section {
                Button("开始导出") {
                    exportData()
                }
                .disabled(isExporting)
                
                if isExporting {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("正在导出...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if !exportMessage.isEmpty {
                    Text(exportMessage)
                        .font(.caption)
                        .foregroundColor(exportMessage.contains("成功") ? .green : .red)
                }
                
                if exportedFileURL != nil {
                    Button("分享文件") {
                        showingShareSheet = true
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .navigationTitle("数据导出")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingShareSheet) {
            if let url = exportedFileURL {
                ShareSheet(activityItems: [url])
            }
        }
    }
    
    private func exportData() {
        isExporting = true
        exportMessage = ""
        exportedFileURL = nil
        
        Task {
            do {
                let fileURL = try createExportFile()
                
                await MainActor.run {
                    self.isExporting = false
                    self.exportMessage = "导出成功！"
                    self.exportedFileURL = fileURL
                }
            } catch {
                await MainActor.run {
                    self.isExporting = false
                    self.exportMessage = "导出失败：\(error.localizedDescription)"
                }
            }
        }
    }
    
    private func createExportFile() throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "tun_export_\(Date().timeIntervalSince1970)"
        
        switch exportFormat {
        case "JSON":
            let fileURL = documentsPath.appendingPathComponent("\(fileName).json")
            let jsonData = try createJSONExport()
            try jsonData.write(to: fileURL)
            return fileURL
        case "CSV":
            let fileURL = documentsPath.appendingPathComponent("\(fileName).csv")
            let csvData = try createCSVExport()
            try csvData.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        case "Excel":
            // TODO: 实现Excel导出
            throw ExportError.unsupportedFormat
        default:
            throw ExportError.unsupportedFormat
        }
    }
    
    private func createJSONExport() throws -> Data {
        // TODO: 从数据库获取实际数据
        let sampleData: [String: Any] = [
            "items": [
                [
                    "id": "1",
                    "name": "示例物品",
                    "category": "食品",
                    "quantity": 1,
                    "expiryDate": "2024-12-31"
                ]
            ],
            "exportDate": ISO8601DateFormatter().string(from: Date()),
            "includeImages": includeImages
        ]
        
        return try JSONSerialization.data(withJSONObject: sampleData, options: .prettyPrinted)
    }
    
    private func createCSVExport() throws -> String {
        // TODO: 从数据库获取实际数据
        var csv = "ID,名称,分类,数量,过期日期\n"
        csv += "1,示例物品,食品,1,2024-12-31\n"
        return csv
    }
}

struct DataImportView: View {
    @State private var showingFilePicker = false
    @State private var isImporting = false
    @State private var importMessage = ""
    
    var body: some View {
        List {
            Section {
                Text("支持导入 JSON、CSV 格式的数据文件")
                    .foregroundColor(.secondary)
                
                Button("选择文件") {
                    showingFilePicker = true
                }
                .disabled(isImporting)
                
                if isImporting {
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("正在导入...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if !importMessage.isEmpty {
                    Text(importMessage)
                        .font(.caption)
                        .foregroundColor(importMessage.contains("成功") ? .green : .red)
                }
            } header: {
                Text("导入数据")
            } footer: {
                Text("导入的数据将与现有数据合并，重复的物品将被跳过")
            }
        }
        .navigationTitle("数据导入")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingFilePicker) {
            DocumentPicker(onDocumentPicked: { url in
                importData(from: url)
            })
        }
    }
    
    private func importData(from url: URL) {
        isImporting = true
        importMessage = ""
        
        Task {
            do {
                let data = try Data(contentsOf: url)
                
                // 检查文件类型
                let fileExtension = url.pathExtension.lowercased()
                
                switch fileExtension {
                case "json":
                    try importJSONData(data)
                case "csv":
                    try importCSVData(data)
                default:
                    throw SettingsImportError.unsupportedFormat
                }
                
                await MainActor.run {
                    self.isImporting = false
                    self.importMessage = "导入成功！"
                }
            } catch {
                await MainActor.run {
                    self.isImporting = false
                    self.importMessage = "导入失败：\(error.localizedDescription)"
                }
            }
        }
    }
    
    private func importJSONData(_ data: Data) throws {
        // TODO: 实现JSON数据导入逻辑
        // 解析JSON并导入到数据库
    }
    
    private func importCSVData(_ data: Data) throws {
        // TODO: 实现CSV数据导入逻辑
        // 解析CSV并导入到数据库
    }
}

enum SettingsImportError: LocalizedError {
    case unsupportedFormat
    case invalidData
    
    var errorDescription: String? {
        switch self {
        case .unsupportedFormat:
            return "不支持的文件格式"
        case .invalidData:
            return "无效的数据格式"
        }
    }
}

struct FeedbackView: View {
    @State private var feedbackText = ""
    @State private var feedbackType = "建议"
    @State private var contactEmail = ""
    @State private var isSubmitting = false
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    Picker("反馈类型", selection: $feedbackType) {
                        Text("建议").tag("建议")
                        Text("问题报告").tag("问题报告")
                        Text("功能请求").tag("功能请求")
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("反馈类型")
                }
                
                Section {
                    TextField("您的邮箱（可选）", text: $contactEmail)
                        .keyboardType(.emailAddress)
                } header: {
                    Text("联系方式")
                }
                
                Section {
                    TextEditor(text: $feedbackText)
                        .frame(minHeight: 100)
                } header: {
                    Text("详细描述")
                } footer: {
                    Text("请详细描述您遇到的问题或建议")
                }
                
                Section {
                    Button(action: {
                        Task {
                            await submitFeedback()
                        }
                    }) {
                        HStack {
                            if isSubmitting {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("提交中...")
                            } else {
                                Text("提交反馈")
                            }
                        }
                    }
                    .disabled(feedbackText.isEmpty || isSubmitting)
                }
            }
            .navigationTitle("意见反馈")
            .navigationBarTitleDisplayMode(.inline)
            .alert("提交成功", isPresented: $showingSuccessAlert) {
                Button("确定") {
                    // 清空表单
                    feedbackText = ""
                    contactEmail = ""
                    feedbackType = "建议"
                }
            } message: {
                Text("感谢您的反馈，我们会认真考虑您的建议！")
            }
            .alert("提交失败", isPresented: $showingErrorAlert) {
                Button("确定") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    @MainActor
    private func submitFeedback() async {
        guard !feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isSubmitting = true
        
        do {
            let apiService = APIService.shared
            
            let feedbackData = FeedbackData(
                type: feedbackType,
                content: feedbackText.trimmingCharacters(in: .whitespacesAndNewlines),
                rating: nil,
                metadata: [
                    "contact_email": contactEmail.trimmingCharacters(in: .whitespacesAndNewlines),
                    "app_version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0",
                    "device_model": UIDevice.current.model,
                    "system_version": UIDevice.current.systemVersion
                ],
                timestamp: ISO8601DateFormatter().string(from: Date())
            )
            
            // 调用API提交反馈
            _ = try await apiService.submitFeedback(feedbackData)
            
            // 提交成功
            showingSuccessAlert = true
            
        } catch {
            // 提交失败
            errorMessage = "提交反馈时发生错误：\(error.localizedDescription)"
            showingErrorAlert = true
        }
        
        isSubmitting = false
    }
}

struct WebView: View {
    let url: String
    @State private var isLoading = true
    @State private var hasError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            WebViewRepresentable(url: url, isLoading: $isLoading, hasError: $hasError, errorMessage: $errorMessage)
            
            if isLoading {
                VStack {
                    ProgressView()
                    Text("正在加载...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
            
            if hasError {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    
                    Text("加载失败")
                        .font(.headline)
                    
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("重新加载") {
                        hasError = false
                        isLoading = true
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.systemBackground))
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct WebViewRepresentable: UIViewRepresentable {
    let url: String
    @Binding var isLoading: Bool
    @Binding var hasError: Bool
    @Binding var errorMessage: String
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        return webView
    }
    
    func updateUIView(_ webView: WKWebView, context: Context) {
        if let url = URL(string: url) {
            let request = URLRequest(url: url)
            webView.load(request)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(isLoading: $isLoading, hasError: $hasError, errorMessage: $errorMessage)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        @Binding var isLoading: Bool
        @Binding var hasError: Bool
        @Binding var errorMessage: String
        
        init(isLoading: Binding<Bool>, hasError: Binding<Bool>, errorMessage: Binding<String>) {
            self._isLoading = isLoading
            self._hasError = hasError
            self._errorMessage = errorMessage
        }
        
        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            isLoading = true
            hasError = false
        }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            isLoading = false
            hasError = false
        }
        
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            isLoading = false
            hasError = true
            errorMessage = error.localizedDescription
        }
        
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            isLoading = false
            hasError = true
            errorMessage = error.localizedDescription
        }
    }
}

enum ExportError: LocalizedError {
    case unsupportedFormat
    case dataNotFound
    case fileCreationFailed
    
    var errorDescription: String? {
        switch self {
        case .unsupportedFormat:
            return "不支持的导出格式"
        case .dataNotFound:
            return "未找到要导出的数据"
        case .fileCreationFailed:
            return "文件创建失败"
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct DocumentPicker: UIViewControllerRepresentable {
    let onDocumentPicked: (URL) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.json, .commaSeparatedText], asCopy: true)
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if let url = urls.first {
                parent.onDocumentPicked(url)
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

#Preview {
    NavigationView {
        SettingsView()
            .environmentObject(AuthViewModel())
    }
}