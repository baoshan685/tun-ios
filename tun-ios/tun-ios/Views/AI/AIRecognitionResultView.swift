//
//  AIRecognitionResultView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI

struct AIRecognitionResultView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = AIRecognitionResultViewModel()
    @State private var selectedSuggestionIndex = 0

    let capturedImage: UIImage?
    let initialResult: AIRecognitionResult?
    let onItemCreated: ((Item) -> Void)?

    init(
        capturedImage: UIImage? = nil,
        recognitionResult: AIRecognitionResult? = nil,
        onItemCreated: ((Item) -> Void)? = nil
    ) {
        self.capturedImage = capturedImage
        self.initialResult = recognitionResult
        self.onItemCreated = onItemCreated
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 渐变背景
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.97, green: 0.98, blue: 0.99), // #f8fafc
                        Color(red: 0.94, green: 0.96, blue: 1.0).opacity(0.4) // #eff6ff66
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // 顶部导航栏
                    navigationHeader

                    // 主要内容区域
                    ScrollView {
                        VStack(spacing: 20) {
                            // 图片预览卡片
                            if let image = viewModel.capturedImage {
                                imagePreviewCard(image)
                                    .offset(y: viewModel.cardAppearOffset)
                                    .opacity(viewModel.contentOpacity)
                            }

                            // AI识别结果卡片
                            if let result = viewModel.recognitionResult {
                                recognitionResultCard(result)
                                    .offset(y: viewModel.cardAppearOffset)
                                    .opacity(viewModel.contentOpacity)
                                    .animation(.easeOut.delay(0.1), value: viewModel.contentOpacity)

                                // 建议操作卡片
                                suggestionsCard(result)
                                    .offset(y: viewModel.cardAppearOffset)
                                    .opacity(viewModel.contentOpacity)
                                    .animation(.easeOut.delay(0.2), value: viewModel.contentOpacity)
                            }

                            // 编辑表单
                            if viewModel.isEditing, let result = viewModel.recognitionResult {
                                editingForm(result)
                                    .offset(y: viewModel.cardAppearOffset)
                                    .opacity(viewModel.contentOpacity)
                                    .animation(.easeOut.delay(0.3), value: viewModel.contentOpacity)
                            }

                            // 底部操作按钮
                            actionButtons
                                .offset(y: viewModel.cardAppearOffset)
                                .opacity(viewModel.contentOpacity)
                                .animation(.easeOut.delay(0.4), value: viewModel.contentOpacity)

                            Spacer(minLength: 100)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                    }
                }

                // 底部导航栏
                VStack {
                    Spacer()
                    bottomNavigationBar
                }

                // 加载遮罩
                if viewModel.isLoading {
                    loadingOverlay
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            setupInitialState()
        }
        .alert("识别失败", isPresented: $viewModel.showingError) {
            Button("重试") {
                if let image = viewModel.capturedImage {
                    viewModel.performRecognition(image: image)
                }
            }
            Button("取消", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
        .sheet(isPresented: $viewModel.showingShareSheet) {
            // 分享视图
        }
        .onChange(of: viewModel.savedItem) { item in
            if let item = item {
                onItemCreated?(item)
                presentationMode.wrappedValue.dismiss()
            }
        }
    }

    // MARK: - 状态设置
    private func setupInitialState() {
        if let image = capturedImage {
            viewModel.capturedImage = image
        }

        if let result = initialResult {
            viewModel.recognitionResult = result
            viewModel.updateEditedItem(from: result)
            viewModel.startAnimations()
        } else if let image = capturedImage {
            viewModel.performRecognition(image: image)
        }
    }

    // MARK: - 顶部导航栏
    private var navigationHeader: some View {
        HStack {
            // 返回按钮
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    .frame(width: 32, height: 32)
                    .background(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
                    .clipShape(Circle())
            }

            Spacer()

            // 标题
            Text("识别结果")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

            Spacer()

            // 更多操作按钮
            Menu {
                Button(action: {
                    viewModel.resetToOriginalResult()
                }) {
                    Label("重置", systemImage: "arrow.counterclockwise")
                }

                Button(action: {
                    // 重新识别
                    if let image = viewModel.capturedImage {
                        viewModel.performRecognition(image: image)
                    }
                }) {
                    Label("重新识别", systemImage: "brain.head.profile")
                }

                Button(action: {
                    viewModel.showingShareSheet = true
                }) {
                    Label("分享结果", systemImage: "square.and.arrow.up")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                    .frame(width: 32, height: 32)
                    .background(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.95))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 0.95, green: 0.96, blue: 0.97).opacity(0.8)), // #f1f5f9cc
            alignment: .bottom
        )
    }

    // MARK: - 图片预览卡片
    private func imagePreviewCard(_ image: UIImage) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // 卡片标题
            HStack {
                Image(systemName: "photo")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc

                Text("原始图片")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

                Spacer()

                // 重新拍照按钮
                Button(action: {
                    // 重新拍照逻辑
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 14))
                        Text("重拍")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(red: 0.86, green: 0.92, blue: 1.0)) // #dbeafe
                    .cornerRadius(16)
                }
            }

            // 图片显示区域
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
                    .frame(height: 200)

                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 200)
                    .clipped()
                    .cornerRadius(20)
                    .overlay(
                        // 图片信息角标
                        VStack {
                            HStack {
                                Spacer()
                                VStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 16))
                                        .foregroundColor(.white)
                                    Text("已识别")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundColor(.white)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(red: 0.13, green: 0.59, blue: 0.95)) // #2296ff
                                .cornerRadius(8)
                                .padding(12)
                            }
                            Spacer()
                        }
                    )
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - AI识别结果卡片
    private func recognitionResultCard(_ result: AIRecognitionResult) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // 卡片标题
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc

                Text("AI识别结果")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

                Spacer()

                // 置信度标签
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.shield")
                        .font(.system(size: 12))
                    Text("\(Int(viewModel.confidenceProgress * 100))%")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.13, green: 0.59, blue: 0.95), // #2296ff
                            Color(red: 0.08, green: 0.36, blue: 0.99)  // #155dfc
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
            }

            // 识别信息展示
            VStack(spacing: 12) {
                // 物品名称
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("物品名称")
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc

                        Text(result.name)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    }

                    Spacer()

                    Button(action: {
                        copyToClipboard(result.name)
                    }) {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 14))
                            .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc
                    }
                }

                // 分割线
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9

                // 详细信息网格
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {

                    if !result.brand.isEmpty {
                        infoItem(title: "品牌", value: result.brand, icon: "building.2")
                    }

                    if !result.category.isEmpty {
                        infoItem(title: "分类", value: result.category, icon: "tag")
                    }

                    infoItem(title: "规格", value: "\(result.quantity) \(result.unit)", icon: "ruler")

                    if let expiryDateString = result.expiryDate, !expiryDateString.isEmpty {
                        infoItem(title: "有效期", value: expiryDateString, icon: "calendar")
                    }
                }

                // 置信度进度条
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("识别置信度")
                            .font(.system(size: 12))
                            .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc

                        Spacer()

                        Text("\(String(format: "%.1f", result.confidence * 100))%")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // 背景
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
                                .frame(height: 6)

                            // 进度
                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.13, green: 0.59, blue: 0.95), // #2296ff
                                            Color(red: 0.08, green: 0.36, blue: 0.99)  // #155dfc
                                        ]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * viewModel.confidenceProgress, height: 6)
                                .animation(.easeOut(duration: 1.0), value: viewModel.confidenceProgress)
                        }
                    }
                    .frame(height: 6)
                }
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white,
                    Color(red: 0.98, green: 0.99, blue: 1.0)  // #fafbff
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.86, green: 0.92, blue: 1.0).opacity(0.5), // #dbeafe80
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    // MARK: - 信息项组件
    private func infoItem(title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc

                Text(title)
                    .font(.system(size: 10))
                    .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc
            }

            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 建议操作卡片
    private func suggestionsCard(_ result: AIRecognitionResult) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // 卡片标题
            HStack {
                Image(systemName: "lightbulb")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 1.0, green: 0.65, blue: 0.0)) // #ffa600

                Text("建议操作")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

                Spacer()
            }

            // 建议列表
            VStack(spacing: 12) {
                suggestionItem(
                    icon: "plus.circle.fill",
                    title: "添加到物品库",
                    description: "将识别结果保存到我的物品库中",
                    color: Color(red: 0.13, green: 0.79, blue: 0.45), // #22ca8d
                    action: {
                        viewModel.saveItem()
                    }
                )

                suggestionItem(
                    icon: "pencil.circle.fill",
                    title: "编辑信息",
                    description: "修正或补充物品信息",
                    color: Color(red: 0.08, green: 0.36, blue: 0.99), // #155dfc
                    action: {
                        viewModel.isEditing = true
                    }
                )

                suggestionItem(
                    icon: "camera.circle.fill",
                    title: "重新拍摄",
                    description: "对物品进行更清晰的拍摄",
                    color: Color(red: 0.98, green: 0.45, blue: 0.0), // #fa7300
                    action: {
                        // 重新拍摄逻辑
                    }
                )
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - 建议项组件
    private func suggestionItem(
        icon: String,
        title: String,
        description: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(0.1))
                    .cornerRadius(8)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

                    Text(description)
                        .font(.system(size: 12))
                        .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc
            }
            .padding(12)
            .background(Color(red: 0.98, green: 0.99, blue: 1.0)) // #fafbff
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: - 编辑表单
    private func editingForm(_ result: AIRecognitionResult) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // 表单标题
            HStack {
                Image(systemName: "pencil.and.outline")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc

                Text("编辑信息")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

                Spacer()

                Button(action: {
                    viewModel.isEditing = false
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.71, green: 0.75, blue: 0.8)) // #b5bfcc
                }
            }

            // 表单字段
            VStack(spacing: 16) {
                // 物品名称
                formField(
                    title: "物品名称",
                    placeholder: "请输入物品名称",
                    text: $viewModel.editedItem.name
                )

                // 品牌
                formField(
                    title: "品牌",
                    placeholder: "请输入品牌名称",
                    text: $viewModel.editedItem.brand
                )

                // 分类选择
                formField(
                    title: "分类",
                    placeholder: "请选择分类",
                    text: $viewModel.editedItem.category
                )

                // 规格
                formField(
                    title: "规格",
                    placeholder: "请输入规格信息",
                    text: $viewModel.editedItem.quantity
                )

                // 有效期
                formField(
                    title: "有效期",
                    placeholder: "请输入有效期",
                    text: $viewModel.editedItem.expiryDate
                )

                // 位置
                formField(
                    title: "存放位置",
                    placeholder: "请选择存放位置",
                    text: $viewModel.editedItem.location
                )

                // 备注
                formField(
                    title: "备注",
                    placeholder: "请输入备注信息",
                    text: $viewModel.editedItem.notes
                )
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
    }

    // MARK: - 表单字段组件
    private func formField(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b

            if title == "备注" {
                TextEditor(text: text)
                    .font(.system(size: 16))
                    .frame(minHeight: 80)
                    .padding(12)
                    .background(Color(red: 0.98, green: 0.99, blue: 1.0)) // #fafbff
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(red: 0.95, green: 0.96, blue: 0.97), lineWidth: 1) // #f1f5f9
                    )
            } else {
                TextField(placeholder, text: text)
                    .font(.system(size: 16))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.98, green: 0.99, blue: 1.0)) // #fafbff
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(red: 0.95, green: 0.96, blue: 0.97), lineWidth: 1) // #f1f5f9
                    )
            }
        }
    }

    // MARK: - 底部操作按钮
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // 主要操作按钮
            Button(action: {
                if viewModel.isEditing {
                    viewModel.saveItem()
                } else {
                    viewModel.saveItem()
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: viewModel.isEditing ? "checkmark.circle.fill" : "plus.circle.fill")
                        .font(.system(size: 16))
                    Text(viewModel.isEditing ? "保存修改" : "保存到物品库")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.13, green: 0.59, blue: 0.95), // #2296ff
                            Color(red: 0.08, green: 0.36, blue: 0.99)  // #155dfc
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .shadow(color: Color(red: 0.08, green: 0.36, blue: 0.99).opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .disabled(viewModel.isLoading)

            // 次要操作按钮
            HStack(spacing: 12) {
                Button(action: {
                    viewModel.showingShareSheet = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14))
                        Text("分享")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.86, green: 0.92, blue: 1.0)) // #dbeafe
                    .cornerRadius(12)
                }

                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14))
                        Text("取消")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.98, green: 0.45, blue: 0.0)) // #fa7300
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(red: 1.0, green: 0.95, blue: 0.95)) // #fff2f2
                    .cornerRadius(12)
                }
            }
        }
    }

    // MARK: - 底部导航栏
    private var bottomNavigationBar: some View {
        HStack(spacing: 0) {
            // 我的家
            bottomNavItem(icon: "house", title: "我的家", isSelected: false)

            // 物品管理
            bottomNavItem(icon: "cube.box", title: "物品管理", isSelected: false)

            // 添加（选中状态）
            bottomNavItem(icon: "plus", title: "添加", isSelected: true)

            // 统计分析
            bottomNavItem(icon: "chart.bar", title: "统计分析", isSelected: false)

            // 我的
            bottomNavItem(icon: "person", title: "我的", isSelected: false)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 34)
        .background(
            Color.white.opacity(0.95)
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(red: 0.89, green: 0.91, blue: 0.94).opacity(0.5)), // #e2e8f080
                    alignment: .top
                )
        )
        .shadow(color: .black.opacity(0.25), radius: 25, x: 0, y: -12)
    }

    private func bottomNavItem(icon: String, title: String, isSelected: Bool) -> some View {
        VStack(spacing: isSelected ? 4 : 6) {
            ZStack {
                if isSelected {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.17, green: 0.5, blue: 1.0), // #2b7fff
                                    Color(red: 0.6, green: 0.06, blue: 0.98)  // #9810fa
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 46, height: 46)
                        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)

                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(Color(red: 0.39, green: 0.46, blue: 0.56)) // #62748e
                }
            }

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? Color(red: 0.08, green: 0.36, blue: 0.99) : Color(red: 0.39, green: 0.46, blue: 0.56)) // #155dfc : #62748e
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80)
    }

    // MARK: - 加载遮罩
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                // 加载动画
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 4)
                        .frame(width: 64, height: 64)

                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.13, green: 0.59, blue: 0.95), // #2296ff
                                    Color(red: 0.08, green: 0.36, blue: 0.99)  // #155dfc
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .frame(width: 64, height: 64)
                        .rotationEffect(.degrees(360))
                        .animation(.linear(duration: 1.0).repeatForever(autoreverses: false), value: viewModel.isLoading)
                }

                Text("AI正在识别...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)

                Text("请稍等片刻")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(32)
            .background(Color.black.opacity(0.8))
            .cornerRadius(16)
        }
    }

    // MARK: - 功能方法
    private func copyToClipboard(_ text: String) {
        #if canImport(UIKit)
        UIPasteboard.general.string = text
        #endif
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: date)
    }
}


// MARK: - 预览
struct AIRecognitionResultView_Previews: PreviewProvider {
    static var previews: some View {
        AIRecognitionResultView(
            recognitionResult: AIRecognitionResult(
                name: "苹果 iPhone 15 Pro",
                category: "电子产品",
                brand: "Apple",
                suggestedPrice: 7999.0,
                quantity: 1.0,
                unit: "台",
                location: "默认位置",
                confidence: 0.95,
                productionDate: nil,
                shelfLife: nil,
                shelfLifeUnit: nil,
                expiryDate: nil,
                consumptionRate: nil,
                aiRecognition: nil
            )
        )
    }
}