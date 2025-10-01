//
//  AddItemView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI
import PhotosUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

// Import models and view models
import Foundation

struct AddItemView: View {
    @EnvironmentObject var itemViewModel: ItemViewModel
    @StateObject private var aiViewModel = AIViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingActionSheet = false
#if canImport(UIKit)
    @State private var selectedImage: UIImage?
#endif
    @State private var recognitionResults: AIRecognitionResult?
    @State private var isProcessingImage = false
    @State private var showingManualInput = false
    @State private var showingOrderImport = false
    @State private var showingAIRecognition = false
    
    // Form fields
    @State private var itemName = ""
    @State private var selectedCategory: ItemCategory = .food
    @State private var brand = ""
    @State private var description = ""
    @State private var quantity = "1"
    @State private var unit = "个"
    @State private var purchaseDate = Date()
    @State private var expiryDate: Date?
    @State private var hasExpiryDate = false
    @State private var selectedLocation: Location?
    @State private var selectedSubLocation: SubLocation?
    @State private var price = ""
    @State private var notes = ""
    
    // Validation
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    // Combine cancellables
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.97, green: 0.98, blue: 0.99), // #f8fafc
                    Color(red: 0.94, green: 0.96, blue: 1.0).opacity(0.3) // #eff6ff4d
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Navigation Bar
                topNavigationBar
                
                // Main Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Physical Item Recognition Card
                        physicalItemCard
                        
                        // Order Recognition Card
                        orderRecognitionCard
                        
                        // AI Smart Recognition Card
                        aiSmartRecognitionCard
                        
                        // Manual Add Card
                        manualAddCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 24) // Normal bottom padding
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .alert("验证失败", isPresented: $showingValidationAlert) {
            Button("确定") {}
        } message: {
            Text(validationMessage)
        }
        .alert("保存失败", isPresented: .constant(itemViewModel.errorMessage != nil)) {
            Button("确定") {
                itemViewModel.clearError()
            }
        } message: {
            if let errorMessage = itemViewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .loadingOverlay(isLoading: itemViewModel.isLoading, message: "保存中...")
        .sheet(isPresented: $showingManualInput) {
            manualInputView
        }
        .sheet(isPresented: $showingOrderImport) {
            OrderImportView()
        }
        .fullScreenCover(isPresented: $showingAIRecognition) {
            AIRecognitionConfirmView()
        }
#if canImport(UIKit)
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .sheet(isPresented: $showingCamera) {
            CameraView(selectedImage: $selectedImage)
        }
#endif
#if canImport(UIKit)
        .onChange(of: selectedImage, initial: false) { _, image in
            if let image = image {
                processImageWithAI(image)
            }
        }
#endif
        .onChange(of: itemViewModel.isLoading, initial: false) { _, isLoading in
            if !isLoading && itemViewModel.errorMessage == nil && showingManualInput {
                // 保存成功，关闭手动输入视图
                showingManualInput = false
                // 重置表单
                resetForm()
                // 返回到主页面
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
    
    // MARK: - Top Navigation Bar
    private var topNavigationBar: some View {
        HStack(spacing: 12) {
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.primary)
                    .frame(width: 28, height: 28)
            }
            
            Text("添加物品")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.white)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 0.89, green: 0.91, blue: 0.94)), // #e2e8f0
            alignment: .bottom
        )
    }
    
    // MARK: - Physical Item Recognition Card
    private var physicalItemCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.94, green: 0.96, blue: 1.0)) // #eff6ff
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "cube.box")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                }
                
                Text("实物识别")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Buttons
            HStack(spacing: 16) {
                // Take Photo Button
                Button(action: {
                    showingCamera = true
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: "camera")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                        
                        Text("拍照添加")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(width: 147, height: 80)
                    .background(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .cornerRadius(28)
                }
                
                // Upload Photo Button
                Button(action: {
                    showingImagePicker = true
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: "photo")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.19, green: 0.25, blue: 0.35)) // #314158
                        
                        Text("上传照片")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.19, green: 0.25, blue: 0.35)) // #314158
                    }
                    .frame(width: 148, height: 80)
                    .background(Color(red: 0.97, green: 0.98, blue: 0.99)) // #f8fafc
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e2e8f0
                    )
                    .cornerRadius(28)
                }
                
                Spacer()
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - Order Recognition Card
    private var orderRecognitionCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.94, green: 0.99, blue: 0.96)) // #f0fdf4
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "doc.text")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.0, green: 0.65, blue: 0.24)) // #00a63e
                }
                
                Text("订单识别")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Buttons
            HStack(spacing: 16) {
                // Upload Screenshot Button
                Button(action: {
                    showingImagePicker = true
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                        
                        Text("上传截图")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .frame(width: 147, height: 80)
                    .background(Color(red: 0.0, green: 0.65, blue: 0.24)) // #00a63e
                    .cornerRadius(28)
                }
                
                // Order Import Button
                Button(action: {
                    showingOrderImport = true
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: "globe")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.19, green: 0.25, blue: 0.35)) // #314158
                        
                        Text("订单导入")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color(red: 0.19, green: 0.25, blue: 0.35)) // #314158
                    }
                    .frame(width: 148, height: 80)
                    .background(Color(red: 0.97, green: 0.98, blue: 0.99)) // #f8fafc
                    .overlay(
                        RoundedRectangle(cornerRadius: 28)
                            .stroke(Color(red: 0.89, green: 0.91, blue: 0.94), lineWidth: 1) // #e2e8f0
                    )
                    .cornerRadius(28)
                }
                
                Spacer()
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - AI Smart Recognition Card
    private var aiSmartRecognitionCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.86, green: 0.92, blue: 0.99)) // #dbeafe
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "sparkles")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                }
                
                Text("AI智能识别")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Description
            Text("支持自动识别物品名称、分类、过期时间等信息，让添加更简单高效")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // AI Recognition View
            if isProcessingImage {
                // Processing state
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.2)
                        .progressViewStyle(CircularProgressViewStyle(tint: Color(red: 0.08, green: 0.36, blue: 0.99)))
                    
                    Text("AI识别中...")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99))
                }
                .frame(height: 80)
            } else if let recognition = recognitionResults {
                // Recognition results
                recognitionResultsView(recognition)
            } else {
                // Action buttons
                HStack(spacing: 16) {
                    Button(action: {
                        showingAIRecognition = true
                    }) {
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.white)

                            Text("拍照识别")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .frame(width: 147, height: 80)
                        .background(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                        .cornerRadius(28)
                    }

                    Button(action: {
                        showingAIRecognition = true
                    }) {
                        VStack(spacing: 8) {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99))

                            Text("选择图片")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99))
                        }
                        .frame(width: 148, height: 80)
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 28)
                                .stroke(Color(red: 0.08, green: 0.36, blue: 0.99), lineWidth: 1)
                        )
                        .cornerRadius(28)
                    }
                    
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.94, green: 0.96, blue: 1.0), // #eff6ff
                    Color(red: 0.98, green: 0.96, blue: 1.0)  // #faf5ff
                ]),
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(28)
        .overlay(
             RoundedRectangle(cornerRadius: 28)
                 .stroke(Color(red: 0.86, green: 0.92, blue: 0.99), lineWidth: 1) // #dbeafe
         )
    }
    
    // MARK: - Manual Add Card
    private var manualAddCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.95, blue: 0.87)) // #fff7de
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "pencil")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.92, green: 0.55, blue: 0.0)) // #eb8c00
                }
                
                Text("手动添加")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
            }
            
            // Description
            Text("直接填写物品信息，快速添加到库存中")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Action Button
            Button(action: {
                showingManualInput = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                    
                    Text("立即添加")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Color(red: 0.92, green: 0.55, blue: 0.0)) // #eb8c00
                .cornerRadius(22)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: Color.black.opacity(0.1), radius: 3, x: 0, y: 1)
        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: -1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.98), lineWidth: 1) // #f1f5f9
        )
    }
     

     
     // MARK: - Manual Input View
    private var manualInputView: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Image Section
                    imageSection
                    
                    // Basic Info Section
                    basicInfoSection
                    
                    // Details Section
                    detailsSection
                    
                    // Location Section
                    locationSection
                    
                    // Additional Info Section
                    additionalInfoSection
                    
                    // Save Button
                    Button(action: {
                        saveItem()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                            
                            Text("保存物品")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            isFormValid ? 
                            Color(red: 0.08, green: 0.36, blue: 0.99) : // #155dfc
                            Color.gray
                        )
                        .cornerRadius(25)
                    }
                    .disabled(!isFormValid)
                    .padding(.top, 20)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            .navigationTitle("手动添加物品")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("取消") {
                    showingManualInput = false
                },
                trailing: Button("保存") {
                    saveItem()
                }
                .disabled(!isFormValid)
            )
        }
    }
    
    // MARK: - AI Recognition View
    private var aiRecognitionView: some View {
        VStack(spacing: 20) {
            if selectedImage == nil {
                // Camera/Photo Selection
                VStack(spacing: 20) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("拍照或选择图片")
                        .font(.title3)
                        .fontWeight(.medium)
                    
                    Text("AI将自动识别物品信息")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    VStack(spacing: 12) {
                        Button("拍照") {
                            showingCamera = true
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        
                        Button("从相册选择") {
                            showingImagePicker = true
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    .frame(maxWidth: 200)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 40)
            } else {
                // Image Preview and Recognition Results
                ScrollView {
                    VStack(spacing: 20) {
                        // Image Preview
                        Image(uiImage: selectedImage!)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 200)
                            .cornerRadius(12)
                        
                        // Recognition Status
                        if isProcessingImage {
                            VStack(spacing: 12) {
                                ProgressView()
                                    .scaleEffect(1.2)
                                Text("AI识别中...")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 20)
                        } else if let recognition = aiViewModel.recognitionResult {
                            // Recognition Results
                            recognitionResultsView(recognition)
                        }
                        
                        // Action Buttons
                        HStack(spacing: 12) {
                            Button("重新拍照") {
                        #if canImport(UIKit)
        selectedImage = nil
#endif
                                aiViewModel.clearImage()
                            }
                            .buttonStyle(SecondaryButtonStyle())
                            
                            Button("使用识别结果") {
                                applyRecognitionResults()
                            }
                            .buttonStyle(PrimaryButtonStyle())
                            .disabled(aiViewModel.recognitionResult == nil)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 20)
                }
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .sheet(isPresented: $showingCamera) {
            CameraView(selectedImage: $selectedImage)
        }
        .onChange(of: selectedImage, initial: false) { _, image in
            if let image = image {
                processImageWithAI(image)
            }
        }
    }
    
    // MARK: - Image Section
    private var imageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("物品图片")
                .font(.headline)
                .fontWeight(.medium)
            
            Button(action: {
                showingActionSheet = true
            }) {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 120)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "camera")
                            .font(.title2)
                            .foregroundColor(.gray)
                        Text("添加图片")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(height: 120)
                    .frame(maxWidth: .infinity)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .actionSheet(isPresented: $showingActionSheet) {
                ActionSheet(
                    title: Text("选择图片"),
                    buttons: [
                        .default(Text("拍照")) {
                            showingCamera = true
                        },
                        .default(Text("从相册选择")) {
                            showingImagePicker = true
                        },
                        .destructive(Text("删除图片")) {
#if canImport(UIKit)
                            selectedImage = nil
#endif
                        },
                        .cancel()
                    ]
                )
            }
        }
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("基本信息")
                .font(.headline)
                .fontWeight(.medium)
            
            VStack(spacing: 12) {
                // Item Name
                VStack(alignment: .leading, spacing: 4) {
                    Text("物品名称 *")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("请输入物品名称", text: $itemName)
                        .textFieldStyle(CustomTextFieldStyle())
                }
                
                // Category
                VStack(alignment: .leading, spacing: 4) {
                    Text("分类")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Menu {
                        ForEach(ItemCategory.allCases, id: \.self) { category in
                            Button(category.displayName) {
                                selectedCategory = category
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedCategory.displayName)
                                .foregroundColor(.primary)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                
                // Brand
                VStack(alignment: .leading, spacing: 4) {
                    Text("品牌")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("请输入品牌", text: $brand)
                        .textFieldStyle(CustomTextFieldStyle())
                }
            }
        }
    }
    
    // MARK: - Details Section
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("详细信息")
                .font(.headline)
                .fontWeight(.medium)
            
            VStack(spacing: 12) {
                // Quantity and Unit
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("数量")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        TextField("1", text: $quantity)
                            .textFieldStyle(CustomTextFieldStyle())
                            .keyboardType(.numberPad)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("单位")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        TextField("个", text: $unit)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                }
                
                // Purchase Date
                VStack(alignment: .leading, spacing: 4) {
                    Text("购买日期")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    DatePicker("", selection: $purchaseDate, displayedComponents: .date)
                        .datePickerStyle(CompactDatePickerStyle())
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                // Expiry Date
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("设置过期日期", isOn: $hasExpiryDate)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if hasExpiryDate {
                        DatePicker("过期日期", selection: Binding(
                            get: { expiryDate ?? Date() },
                            set: { expiryDate = $0 }
                        ), displayedComponents: .date)
                        .datePickerStyle(CompactDatePickerStyle())
                    }
                }
            }
        }
    }
    
    // MARK: - Location Section
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("存放位置")
                .font(.headline)
                .fontWeight(.medium)
            
            VStack(spacing: 12) {
                // Location Picker
                NavigationLink(destination: LocationPickerView(
                    selectedLocation: $selectedLocation,
                    selectedSubLocation: $selectedSubLocation
                )) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("位置")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            if let location = selectedLocation {
                                Text(location.name)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            } else {
                                Text("选择位置")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    // MARK: - Additional Info Section
    private var additionalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("其他信息")
                .font(.headline)
                .fontWeight(.medium)
            
            VStack(spacing: 12) {
                // Price
                VStack(alignment: .leading, spacing: 4) {
                    Text("价格")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("请输入价格", text: $price)
#if canImport(UIKit)
                        .keyboardType(.decimalPad)
#endif
                        .textFieldStyle(CustomTextFieldStyle())
                }
                
                // Description
                VStack(alignment: .leading, spacing: 4) {
                    Text("描述")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("请输入描述", text: $description, axis: .vertical)
                        .textFieldStyle(CustomTextFieldStyle())
                        .lineLimit(3...6)
                }
                
                // Notes
                VStack(alignment: .leading, spacing: 4) {
                    Text("备注")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    TextField("请输入备注", text: $notes, axis: .vertical)
                        .textFieldStyle(CustomTextFieldStyle())
                        .lineLimit(2...4)
                }
            }
        }
    }
    
    // MARK: - Recognition Results View
    @ViewBuilder
    private func recognitionResultsView(_ recognition: AIRecognitionResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("识别结果")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("置信度: \(Int(recognition.confidence * 100))%")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 8) {
                recognitionResultRows(recognition)
            }
            .padding(12)
            .background(Color.white)
            .cornerRadius(12)
            
            Button(action: {
                applyRecognitionResults()
            }) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                    
                    Text("应用识别结果")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(Color(red: 0.08, green: 0.36, blue: 0.99))
                .cornerRadius(20)
            }
        }
    }
    
    @ViewBuilder
    private func recognitionResultRows(_ recognition: AIRecognitionResult) -> some View {
        VStack(spacing: 8) {
            if !recognition.name.isEmpty {
                resultRow(title: "物品名称", value: recognition.name)
            }
            
            if !recognition.category.isEmpty {
                resultRow(title: "分类", value: recognition.category)
            }
            
            if !recognition.brand.isEmpty {
                resultRow(title: "品牌", value: recognition.brand)
            }
            
            if let price = recognition.price, price > 0 {
                resultRow(title: "价格", value: "¥\(String(format: "%.2f", price))")
            }
            
            if recognition.quantity > 0 {
                resultRow(title: "数量", value: "\(Int(recognition.quantity)) \(recognition.unit)")
            }
            
            if let expiryDateString = recognition.expiryDate {
                resultRow(title: "过期日期", value: expiryDateString)
            }
        }
    }
    
    private func resultRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.primary)
        }
    }
    
    // MARK: - Computed Properties
    private var isFormValid: Bool {
        !itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    // MARK: - Helper Methods
    private func applyRecognitionResults() {
        guard let recognition = recognitionResults else { return }
        
        if !recognition.name.isEmpty {
            itemName = recognition.name
        }
        
        if !recognition.brand.isEmpty {
            brand = recognition.brand
        }
        
        // Note: AIRecognitionResult doesn't have a description property
        // We can use extractedInfo or other available fields if needed
        
        if let category = ItemCategory.allCases.first(where: { $0.displayName.contains(recognition.category) || recognition.category.contains($0.displayName) }) {
            selectedCategory = category
        }
        
        if let price = recognition.price, price > 0 {
            self.price = String(format: "%.2f", price)
        }
        
        if let expiryDateString = recognition.expiryDate {
            // 尝试将字符串转换为Date
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            if let date = formatter.date(from: expiryDateString) {
                self.expiryDate = date
                hasExpiryDate = true
            }
        }
        
        // Show manual input view to review and edit
        showingManualInput = true
    }

    private func saveItem() {
        guard isFormValid else {
            validationMessage = "请填写物品名称"
            showingValidationAlert = true
            return
        }
        
        // 将表单数据设置到ItemViewModel的属性中
        itemViewModel.itemName = itemName.trimmingCharacters(in: .whitespacesAndNewlines)
        itemViewModel.itemCategory = selectedCategory
        itemViewModel.itemBrand = brand.isEmpty ? "" : brand
        itemViewModel.itemQuantity = Double(quantity) ?? 1.0
        itemViewModel.itemPrice = price.isEmpty ? 0.0 : Double(price) ?? 0.0
        itemViewModel.itemPurchaseDate = purchaseDate
        itemViewModel.itemExpiryDate = hasExpiryDate ? expiryDate : nil
        itemViewModel.itemLocation = selectedLocation
        itemViewModel.itemSubLocation = selectedSubLocation
        itemViewModel.itemNotes = notes.isEmpty ? "" : notes
        
        itemViewModel.createItem()
    }
    
    private func resetForm() {
        itemName = ""
        selectedCategory = .food
        brand = ""
        description = ""
        quantity = "1"
        unit = "个"
        purchaseDate = Date()
        expiryDate = nil
        hasExpiryDate = false
        selectedLocation = nil
        selectedSubLocation = nil
        price = ""
        notes = ""
#if canImport(UIKit)
        selectedImage = nil
#endif
        recognitionResults = nil
        isProcessingImage = false
    }
    
#if canImport(UIKit)
    private func processImageWithAI(_ image: UIImage) {
        isProcessingImage = true
        
        // 设置图片到 AIViewModel
        aiViewModel.setImage(image, source: .photoLibrary)
        
        // 开始识别
        aiViewModel.recognizeImage()
        
        // 监听识别结果
        aiViewModel.$recognitionResult
            .receive(on: DispatchQueue.main)
            .sink { result in
                if let result = result {
                    recognitionResults = result
                    isProcessingImage = false
                }
            }
            .store(in: &cancellables)
        
        // 监听错误
        aiViewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { errorMessage in
                if errorMessage != nil {
                    isProcessingImage = false
                    print("图像识别失败: \(errorMessage ?? "未知错误")")
                }
            }
            .store(in: &cancellables)
        
        // 监听加载状态
        aiViewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { isLoading in
                if !isLoading {
                    isProcessingImage = false
                }
            }
            .store(in: &cancellables)
    }
#endif
}

// MARK: - Supporting Views
#if canImport(UIKit)
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        
        init(_ parent: ImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .camera
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraView
        
        init(_ parent: CameraView) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}
#endif

// MARK: - Preview
struct AddItemView_Previews: PreviewProvider {
    static var previews: some View {
        AddItemView()
            .environmentObject(ItemViewModel())
    }
}