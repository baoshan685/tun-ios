//
//  AIEditItemView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI
import UIKit

struct AIEditItemView: View {
    @Environment(\.presentationMode) var presentationMode
    @StateObject private var viewModel = AIRecognitionResultViewModel()
    @State private var showingSuccess = false

    let capturedImage: UIImage?
    let recognitionResult: AIRecognitionResult?
    let onItemSaved: ((Item) -> Void)?

    init(
        capturedImage: UIImage? = nil,
        recognitionResult: AIRecognitionResult? = nil,
        onItemSaved: ((Item) -> Void)? = nil
    ) {
        self.capturedImage = capturedImage
        self.recognitionResult = recognitionResult
        self.onItemSaved = onItemSaved
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if viewModel.isLoading {
                    ProgressView("保存中...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.systemBackground))
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // AI识别结果卡片
                            if let result = recognitionResult {
                                aiRecognitionCard(result: result)
                            }

                            // 编辑表单
                            editForm

                            // 保存按钮
                            Button(action: {
                                viewModel.saveItem()
                            }) {
                                Text("保存物品")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(10)
                            }
                            .padding(.horizontal)
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("编辑物品信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .alert("保存成功", isPresented: $viewModel.showingSuccess) {
                Button("确定") {
                    presentationMode.wrappedValue.dismiss()
                }
            } message: {
                Text("物品已成功保存")
            }
            .alert("保存失败", isPresented: $viewModel.showingError) {
                Button("确定") { }
            } message: {
                Text(viewModel.errorMessage)
            }
            .onChange(of: viewModel.savedItem) { item in
                if let item = item {
                    onItemSaved?(item)
                    presentationMode.wrappedValue.dismiss()
                }
            }
            .onAppear {
                if let result = recognitionResult {
                    viewModel.recognitionResult = result
                    viewModel.capturedImage = capturedImage
                    viewModel.populateEditedItem(from: result)
                }
            }
        }
    }

    // MARK: - AI识别结果卡片
    private func aiRecognitionCard(result: AIRecognitionResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)

                Text("AI识别完成")
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                Text("置信度: \(Int(result.confidence * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                infoRow(title: "物品名称", value: result.name)
                infoRow(title: "品牌", value: result.brand)
                infoRow(title: "分类", value: result.category)
                infoRow(title: "数量", value: "\(result.quantity) \(result.unit)")
                if let price = result.suggestedPrice {
                    infoRow(title: "建议价格", value: "¥\(String(format: "%.2f", price))")
                }
                infoRow(title: "建议位置", value: result.location)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    // MARK: - 编辑表单
    private var editForm: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("编辑信息")
                .font(.headline)
                .foregroundColor(.primary)

            VStack(spacing: 12) {
                formField(title: "物品名称", text: binding(for: \.name), placeholder: "请输入物品名称")
                formField(title: "品牌", text: binding(for: \.brand), placeholder: "请输入品牌")
                formField(title: "分类", text: binding(for: \.category), placeholder: "请输入分类")
                formField(title: "数量", text: binding(for: \.quantity), placeholder: "请输入数量")
                formField(title: "过期日期", text: binding(for: \.expiryDate), placeholder: "YYYY-MM-DD")
                formField(title: "位置", text: binding(for: \.location), placeholder: "请输入位置")
                formField(title: "子位置", text: binding(for: \.subLocation), placeholder: "请输入子位置")

                // 备注文本框
                VStack(alignment: .leading, spacing: 4) {
                    Text("备注")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    TextEditor(text: binding(for: \.notes))
                        .frame(height: 80)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            }
        }
    }

    // MARK: - 辅助视图
    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title + ":")
                .font(.subheadline)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .foregroundColor(.primary)
        }
    }

    private func formField(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)

            TextField(placeholder, text: text)
                .padding(12)
                .background(Color(.systemGray6))
                .cornerRadius(8)
                .textFieldStyle(PlainTextFieldStyle())
        }
    }

    // MARK: - 绑定辅助方法
    private func binding(for keyPath: WritableKeyPath<EditedItem, String>) -> Binding<String> {
        return Binding(
            get: { viewModel.editedItem[keyPath: keyPath] },
            set: { viewModel.editedItem[keyPath: keyPath] = $0 }
        )
    }
}

#Preview {
    AIEditItemView(
        capturedImage: nil,
        recognitionResult: AIRecognitionResult(
            name: "测试物品",
            category: "食品",
            brand: "测试品牌",
            suggestedPrice: 99.0,
            quantity: 1.0,
            unit: "个",
            location: "冰箱",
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