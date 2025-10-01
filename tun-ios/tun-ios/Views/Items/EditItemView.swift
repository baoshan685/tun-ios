//
//  EditItemView.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import SwiftUI
import PhotosUI

struct EditItemView: View {
    let item: Item
    @EnvironmentObject var itemViewModel: ItemViewModel
    @Environment(\.presentationMode) var presentationMode
    
    // Form fields
    @State private var name: String
    @State private var selectedCategory: ItemCategory
    @State private var brand: String
    @State private var description: String
    @State private var quantity: String
    @State private var unit: String
    @State private var price: String
    @State private var purchaseDate: Date
    @State private var expiryDate: Date?
    @State private var notes: String
    
    // Location fields
    @State private var selectedLocation: String
    @State private var selectedSubLocation: String
    
    // Image handling
    @State private var selectedImage: UIImage?
    @State private var showingImagePicker = false
    @State private var imagePickerSourceType: UIImagePickerController.SourceType = .photoLibrary
    @State private var showingImageSourceActionSheet = false
    
    // UI state
    @State private var showingLocationPicker = false
    @State private var hasExpiryDate: Bool
    @State private var showingDeleteImageAlert = false
    
    // Validation
    @State private var nameError: String?
    @State private var quantityError: String?
    @State private var priceError: String?
    
    init(item: Item) {
        self.item = item
        _name = State(initialValue: item.name)
        _selectedCategory = State(initialValue: item.category)
        _brand = State(initialValue: item.brand ?? "")
        _description = State(initialValue: item.notes ?? "")
        _quantity = State(initialValue: String(item.quantity))
        _unit = State(initialValue: item.unit)
        _price = State(initialValue: item.price != nil ? String(format: "%.2f", item.price!) : "")
        _purchaseDate = State(initialValue: item.purchaseDate ?? Date())
        _expiryDate = State(initialValue: item.expiryDate)
        _notes = State(initialValue: item.notes ?? "")
        _selectedLocation = State(initialValue: item.location)
        _selectedSubLocation = State(initialValue: item.subLocation ?? "")
        _hasExpiryDate = State(initialValue: item.expiryDate != nil)
    }
    
    var body: some View {
        NavigationView {
            Form {
                // Image Section
                imageSection
                
                // Basic Info Section
                basicInfoSection
                
                // Category Section
                categorySection
                
                // Quantity Section
                quantitySection
                
                // Price Section
                priceSection
                
                // Dates Section
                datesSection
                
                // Location Section
                locationSection
                
                // Notes Section
                notesSection
            }
            .navigationTitle("编辑物品")
            .navigationBarItems(
                leading: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button("保存") {
                    saveItem()
                }
                .disabled(!isFormValid)
            )
        }
        .sheet(isPresented: $showingImagePicker) {
            EditImagePicker(
                selectedImage: $selectedImage,
                sourceType: imagePickerSourceType
            )
        }
        .sheet(isPresented: $showingLocationPicker) {
            // TODO: 修复LocationPickerView类型不匹配问题
            // LocationPickerView(
            //     selectedLocation: $selectedLocation,
            //     selectedSubLocation: $selectedSubLocation
            // )
            Text("位置选择器暂时不可用")
        }
        .actionSheet(isPresented: $showingImageSourceActionSheet) {
            ActionSheet(
                title: Text("选择图片来源"),
                buttons: [
                    .default(Text("相机")) {
                        imagePickerSourceType = .camera
                        showingImagePicker = true
                    },
                    .default(Text("相册")) {
                        imagePickerSourceType = .photoLibrary
                        showingImagePicker = true
                    },
                    .cancel()
                ]
            )
        }
        .alert("删除图片", isPresented: $showingDeleteImageAlert) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                selectedImage = nil
            }
        } message: {
            Text("确定要删除当前图片吗？")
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
        .onChange(of: itemViewModel.errorMessage, initial: false) { _, errorMessage in
            if errorMessage == nil && !itemViewModel.isLoading {
                // 如果没有错误且不在加载中，说明操作成功
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
        .loadingOverlay(isLoading: itemViewModel.isLoading, message: "保存中...")
    }
    
    // MARK: - Image Section
    private var imageSection: some View {
        Section("图片") {
            VStack(spacing: 12) {
                // Current Image Display
                if let selectedImage = selectedImage {
                    Image(uiImage: selectedImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 200)
                        .clipped()
                        .cornerRadius(12)
                } else if let images = item.images, let firstImage = images.first {
                    AsyncImage(url: URL(string: firstImage)) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        Rectangle()
                            .fill(Color(.systemGray5))
                            .overlay(
                                ProgressView()
                            )
                    }
                    .frame(height: 200)
                    .clipped()
                    .cornerRadius(12)
                } else {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 200)
                        .cornerRadius(12)
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "photo")
                                    .font(.title)
                                    .foregroundColor(.gray)
                                Text("暂无图片")
                                    .font(AppFonts.caption1())
                                    .foregroundColor(.gray)
                            }
                        )
                }
                
                // Image Action Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        showingImageSourceActionSheet = true
                    }) {
                        HStack {
                            Image(systemName: selectedImage != nil || (item.images?.isEmpty == false) ? "camera.fill" : "plus")
                             Text(selectedImage != nil || (item.images?.isEmpty == false) ? "更换图片" : "添加图片")
                        }
                        .font(AppFonts.subheadline())
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                    
                    if selectedImage != nil || (item.images?.isEmpty == false) {
                        Button(action: {
                            showingDeleteImageAlert = true
                        }) {
                            HStack {
                                Image(systemName: "trash")
                                Text("删除")
                            }
                            .font(AppFonts.subheadline())
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Basic Info Section
    private var basicInfoSection: some View {
        Section("基本信息") {
            // Name Field
            VStack(alignment: .leading, spacing: 4) {
                TextField("物品名称", text: $name)
                    .textFieldStyle(CustomTextFieldStyle())
                    .onChange(of: name, initial: false) { _, _ in
                            validateName()
                        }
                
                if let nameError = nameError {
                    Text(nameError)
                        .font(AppFonts.caption1())
                        .foregroundColor(.red)
                }
            }
            
            // Brand Field
            TextField("品牌（可选）", text: $brand)
                .textFieldStyle(CustomTextFieldStyle())
            
            // Description Field
            VStack(alignment: .leading, spacing: 8) {
                Text("描述")
                    .font(AppFonts.subheadline())
                    .foregroundColor(.secondary)
                
                TextEditor(text: $description)
                    .frame(minHeight: 80)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
        }
    }
    
    // MARK: - Category Section
    private var categorySection: some View {
        Section("分类") {
            Picker("分类", selection: $selectedCategory) {
                ForEach(ItemCategory.allCases, id: \.self) { category in
                    HStack {
                        Text(category.icon)
                        Text(category.displayName)
                    }
                    .tag(category)
                }
            }
            .pickerStyle(MenuPickerStyle())
        }
    }
    
    // MARK: - Quantity Section
    private var quantitySection: some View {
        Section("数量") {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    TextField("数量", text: $quantity)
                        .keyboardType(.numberPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .onChange(of: quantity, initial: false) { _, _ in
                            validateQuantity()
                        }
                    
                    if let quantityError = quantityError {
                        Text(quantityError)
                            .font(AppFonts.caption1())
                            .foregroundColor(.red)
                    }
                }
                
                TextField("单位", text: $unit)
                    .textFieldStyle(CustomTextFieldStyle())
                    .frame(width: 80)
            }
        }
    }
    
    // MARK: - Price Section
    private var priceSection: some View {
        Section("价格") {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("¥")
                        .font(AppFonts.headline())
                        .foregroundColor(.secondary)
                    
                    TextField("价格（可选）", text: $price)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(CustomTextFieldStyle())
                        .onChange(of: price, initial: false) { _, _ in
                            validatePrice()
                        }
                }
                
                if let priceError = priceError {
                    Text(priceError)
                        .font(AppFonts.caption1())
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Dates Section
    private var datesSection: some View {
        Section("日期") {
            // Purchase Date
            DatePicker(
                "购买日期",
                selection: $purchaseDate,
                displayedComponents: .date
            )
            
            // Expiry Date Toggle
            Toggle("设置过期时间", isOn: $hasExpiryDate)
                .onChange(of: hasExpiryDate, initial: false) { _, hasExpiry in
                    if hasExpiry {
                        expiryDate = Calendar.current.date(byAdding: .month, value: 1, to: purchaseDate) ?? Date()
                    } else {
                        expiryDate = nil
                    }
                }
            
            // Expiry Date Picker
            if hasExpiryDate {
                DatePicker(
                    "过期时间",
                    selection: Binding(
                        get: { expiryDate ?? Date() },
                        set: { expiryDate = $0 }
                    ),
                    displayedComponents: .date
                )
            }
        }
    }
    
    // MARK: - Location Section
    private var locationSection: some View {
        Section("存放位置") {
            Button(action: {
                showingLocationPicker = true
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        if !selectedLocation.isEmpty {
                            HStack {
                                Image(systemName: "location")
                                    .foregroundColor(.blue)
                                Text(selectedLocation)
                                    .foregroundColor(.primary)
                            }
                            
                            if !selectedSubLocation.isEmpty {
                                HStack {
                                    Image(systemName: "arrow.turn.down.right")
                                        .foregroundColor(.gray)
                                        .font(AppFonts.caption1())
                                    Image(systemName: "folder")
                                        .foregroundColor(.secondary)
                                    Text(selectedSubLocation)
                                        .foregroundColor(.secondary)
                                }
                                .font(AppFonts.caption1())
                            }
                        } else {
                            HStack {
                                Image(systemName: "location")
                                    .foregroundColor(.gray)
                                Text("选择存放位置")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(AppFonts.caption1())
                        .foregroundColor(.gray)
                }
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Notes Section
    private var notesSection: some View {
        Section("备注") {
            VStack(alignment: .leading, spacing: 8) {
                TextEditor(text: $notes)
                    .frame(minHeight: 60)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
        }
    }
    
    // MARK: - Validation
    private var isFormValid: Bool {
        return nameError == nil &&
               quantityError == nil &&
               priceError == nil &&
               !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               !quantity.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
               !unit.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func validateName() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedName.isEmpty {
            nameError = "请输入物品名称"
        } else if trimmedName.count > 50 {
            nameError = "物品名称不能超过50个字符"
        } else {
            nameError = nil
        }
    }
    
    private func validateQuantity() {
        let trimmedQuantity = quantity.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedQuantity.isEmpty {
            quantityError = "请输入数量"
        } else if Int(trimmedQuantity) == nil || Int(trimmedQuantity)! <= 0 {
            quantityError = "请输入有效的数量"
        } else {
            quantityError = nil
        }
    }
    
    private func validatePrice() {
        let trimmedPrice = price.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedPrice.isEmpty {
            if Double(trimmedPrice) == nil || Double(trimmedPrice)! < 0 {
                priceError = "请输入有效的价格"
            } else {
                priceError = nil
            }
        } else {
            priceError = nil
        }
    }
    
    // MARK: - Save Item
    private func saveItem() {
        // Validate all fields
        validateName()
        validateQuantity()
        validatePrice()
        
        guard isFormValid else { return }
        
        // 填充ItemViewModel的表单数据
         itemViewModel.itemName = name.trimmingCharacters(in: .whitespacesAndNewlines)
         itemViewModel.itemCategory = selectedCategory
         itemViewModel.itemBrand = brand.trimmingCharacters(in: .whitespacesAndNewlines)
         itemViewModel.itemQuantity = Double(quantity.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0.0
         itemViewModel.itemPrice = price.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.0 : (Double(price.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0.0)
         itemViewModel.itemPurchaseDate = purchaseDate
         itemViewModel.itemExpiryDate = hasExpiryDate ? expiryDate : nil
         itemViewModel.itemNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 调用updateItem方法，传入原始item对象
        itemViewModel.updateItem(item)
    }
}

// MARK: - Image Picker
struct EditImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: EditImagePicker
        
        init(_ parent: EditImagePicker) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let editedImage = info[.editedImage] as? UIImage {
                parent.selectedImage = editedImage
            } else if let originalImage = info[.originalImage] as? UIImage {
                parent.selectedImage = originalImage
            }
            
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

// MARK: - Preview
struct EditItemView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleItem = Item(
            id: 1,
            userId: 1,
            name: "苹果",
            category: ItemCategory.food,
            brand: "红富士",
            quantity: 5.0,
            unit: "个",
            price: 12.5,
            purchaseDate: Date(),
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()),
            location: "冰箱",
            subLocation: "冷藏室",
            notes: "放在冰箱里保存",
            images: nil,
            barcode: nil,
            tags: nil,
            consumptionRate: nil,
            aiRecognition: nil,
            autoConsumption: nil,
            isRestocked: nil,
            isProcessed: nil,
            status: .normal,
            createdAt: Date(),
            updatedAt: Date()
        )
        
        EditItemView(item: sampleItem)
            .environmentObject(ItemViewModel())
    }
}