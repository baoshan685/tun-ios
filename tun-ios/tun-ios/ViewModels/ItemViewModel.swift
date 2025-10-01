//
//  ItemViewModel.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Item View Model
class ItemViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var items: [Item] = []
    @Published var filteredItems: [Item] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedItem: Item?
    
    // Search and Filter
    @Published var searchText = ""
    @Published var selectedCategory: ItemCategory?
    @Published var selectedStatus: ItemStatus?
    @Published var sortOption: SortOption = .nameAsc
    
    // Pagination
    @Published var currentPage = 1
    @Published var hasMorePages = true
    @Published var totalItems = 0
    
    // Form Data
    @Published var itemName = ""
    @Published var itemDescription = ""
    @Published var itemCategory: ItemCategory = .food
    @Published var itemBrand = ""
    @Published var itemModel = ""
    @Published var itemPrice: Double = 0.0
    @Published var itemLocation: Location?
    @Published var itemQuantity: Double = 1.0
    @Published var itemStatus: ItemStatus = .normal
    @Published var itemSubLocation: SubLocation?
    @Published var itemPurchaseDate = Date()
    @Published var itemExpiryDate: Date?
    @Published var itemNotes = ""
    @Published var itemTags: [String] = []
    @Published var itemImages: [String] = []
    
    // Validation
    @Published var nameError: String?
    @Published var categoryError: String?
    @Published var quantityError: String?
    @Published var priceError: String?
    
    // MARK: - Private Properties
    private let apiService = APIService.shared
    private var cancellables = Set<AnyCancellable>()
    private let itemsPerPage = 20
    
    // MARK: - Enums
    enum SortOption: String, CaseIterable {
        case nameAsc = "name_asc"
        case nameDesc = "name_desc"
        case dateAsc = "created_at_asc"
        case dateDesc = "created_at_desc"
        case expiryAsc = "expiry_asc"
        case expiryDesc = "expiry_desc"
        
        var displayName: String {
            switch self {
            case .nameAsc: return "名称 A-Z"
            case .nameDesc: return "名称 Z-A"
            case .dateAsc: return "添加时间 ↑"
            case .dateDesc: return "添加时间 ↓"
            case .expiryAsc: return "过期时间 ↑"
            case .expiryDesc: return "过期时间 ↓"
            }
        }
    }
    
    // MARK: - Computed Properties
    var isFormValid: Bool {
        return !itemName.isEmpty &&
               itemQuantity > 0.0 &&
               nameError == nil &&
               quantityError == nil &&
               priceError == nil
    }
    
    var expiringItems: [Item] {
        let calendar = Calendar.current
        let threeDaysFromNow = calendar.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        
        return items.filter { item in
            guard let expiryDate = item.expiryDate else { return false }
            return expiryDate <= threeDaysFromNow && expiryDate >= Date()
        }
    }
    
    var expiredItems: [Item] {
        return items.filter { item in
            guard let expiryDate = item.expiryDate else { return false }
            return expiryDate < Date()
        }
    }
    
    var lowStockItems: [Item] {
        return items.filter { item in
            item.quantity <= 5.0 // 使用默认最小库存量
        }
    }
    
    // MARK: - Status Calculation
    func calculateItemStatus(for item: Item) -> ItemStatus {
        // 首先检查是否已用完
        if item.quantity <= 0 {
            return .usedUp
        }
        
        // 检查库存不足
        if item.quantity <= 5.0 {
            return .lowStock
        }
        
        // 检查过期状态
        if let expiryDate = item.expiryDate {
            let calendar = Calendar.current
            let now = Date()
            let daysUntilExpiry = calendar.dateComponents([.day], from: now, to: expiryDate).day ?? 0
            
            if daysUntilExpiry < 0 {
                return .expired
            } else if daysUntilExpiry <= 3 {
                return .expiringSoon
            } else if daysUntilExpiry <= 7 {
                return .expiring
            }
        }
        
        return .normal
    }
    
    // 批量更新物品状态
    func updateItemsStatus() {
        for i in 0..<items.count {
            let calculatedStatus = calculateItemStatus(for: items[i])
            if items[i].status != calculatedStatus {
                items[i].status = calculatedStatus
            }
        }
        filterItems()
    }
    
    // MARK: - Initialization
    init() {
        setupBindings()
        loadItems()
    }
    
    private func setupBindings() {
        // Search text binding
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.filterItems()
            }
            .store(in: &cancellables)
        
        // Category filter binding
        $selectedCategory
            .sink { [weak self] _ in
                self?.filterItems()
            }
            .store(in: &cancellables)
        
        // Status filter binding
        $selectedStatus
            .sink { [weak self] _ in
                self?.filterItems()
            }
            .store(in: &cancellables)
        
        // Sort option binding
        $sortOption
            .sink { [weak self] _ in
                self?.sortItems()
            }
            .store(in: &cancellables)
        
        // Form validation
        $itemName
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .sink { [weak self] name in
                self?.validateName(name)
            }
            .store(in: &cancellables)
        
        $itemQuantity
            .sink { [weak self] quantity in
                self?.validateQuantity(quantity)
            }
            .store(in: &cancellables)
        
        $itemPrice
            .sink { [weak self] price in
                self?.validatePrice(price)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Validation Methods
    private func validateName(_ name: String) {
        if name.isEmpty {
            nameError = "物品名称不能为空"
        } else if name.count > 100 {
            nameError = "物品名称不能超过100个字符"
        } else {
            nameError = nil
        }
    }
    
    private func validateQuantity(_ quantity: Double) {
        if quantity <= 0.0 {
            quantityError = "数量必须大于0"
        } else if quantity > 999999.0 {
            quantityError = "数量不能超过999999"
        } else {
            quantityError = nil
        }
    }
    
    private func validatePrice(_ price: Double) {
        if price < 0 {
            priceError = "价格不能为负数"
        } else if price > 999999.99 {
            priceError = "价格不能超过999999.99"
        } else {
            priceError = nil
        }
    }
    
    // MARK: - Data Loading
    func loadItems(refresh: Bool = false) {
        if refresh {
            currentPage = 1
            hasMorePages = true
        }
        
        guard hasMorePages else { return }
        
        isLoading = true
        errorMessage = nil
        
        // 调试日志
        print("🔄 加载物品数据，页码：\(currentPage)，刷新：\(refresh)")
        
        apiService.getItems()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        print("❌ 加载物品失败：\(error)")
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    print("✅ 收到物品响应：\(response)")
                    
                    // response现在是ItemsListResponse
                    if let data = response.data {
                        print("📦 数据包含 \(data.items.count) 个物品")
                        print("📊 分页信息：第\(data.pagination.page)页，共\(data.pagination.totalPages)页，总计\(data.pagination.total)个物品")
                        
                        if refresh {
                            self?.items = data.items
                        } else {
                            self?.items.append(contentsOf: data.items)
                        }
                        
                        self?.totalItems = data.pagination.total
                        self?.hasMorePages = data.pagination.page < data.pagination.totalPages
                        self?.currentPage = data.pagination.page + 1
                        self?.updateItemsStatus() // 更新物品状态
                        
                        print("🎯 当前物品总数：\(self?.items.count ?? 0)")
                    } else {
                        print("⚠️ 响应中没有数据")
                        self?.errorMessage = "响应中没有数据"
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func loadMoreItems() {
        loadItems()
    }
    
    func refreshItems() {
        loadItems(refresh: true)
    }
    
    // MARK: - Filtering and Sorting
    private func filterItems() {
        var filtered = items
        
        // Search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { item in
                item.name.localizedCaseInsensitiveContains(searchText) ||
                // item.description?.localizedCaseInsensitiveContains(searchText) == true || // description属性不存在
                item.brand?.localizedCaseInsensitiveContains(searchText) == true ||
                // item.model?.localizedCaseInsensitiveContains(searchText) == true // model属性不存在
                false // 临时占位符，需要根据实际需求调整搜索逻辑
            }
        }
        
        // Category filter
        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }
        
        // Status filter
        if let status = selectedStatus {
            filtered = filtered.filter { $0.status == status }
        }
        
        filteredItems = filtered
        sortItems()
    }
    
    private func sortItems() {
        switch sortOption {
        case .nameAsc:
            filteredItems.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .nameDesc:
            filteredItems.sort { $0.name.localizedCompare($1.name) == .orderedDescending }
        case .dateAsc:
            filteredItems.sort { $0.createdAt < $1.createdAt }
        case .dateDesc:
            filteredItems.sort { $0.createdAt > $1.createdAt }
        case .expiryAsc:
            filteredItems.sort { item1, item2 in
                guard let date1 = item1.expiryDate else { return false }
                guard let date2 = item2.expiryDate else { return true }
                return date1 < date2
            }
        case .expiryDesc:
            filteredItems.sort { item1, item2 in
                guard let date1 = item1.expiryDate else { return true }
                guard let date2 = item2.expiryDate else { return false }
                return date1 > date2
            }
        }
    }
    
    // MARK: - CRUD Operations
    func consumeItem(_ itemId: Int, quantity: Int) {
        guard let itemIndex = items.firstIndex(where: { $0.id == itemId }) else {
            errorMessage = "物品不存在"
            return
        }
        
        let item = items[itemIndex]
        let newQuantity = max(0, item.quantity - Double(quantity))
        
        // 创建更新请求
        let request = UpdateItemRequest(
            name: item.name,
            category: item.category,
            brand: item.brand,
            quantity: newQuantity,
            unit: item.unit,
            price: item.price,
            purchaseDate: item.purchaseDate,
            productionDate: item.productionDate,
            shelfLife: item.shelfLife,
            shelfLifeUnit: item.shelfLifeUnit,
            expiryDate: item.expiryDate,
            location: item.location,
            subLocation: item.subLocation,
            notes: item.notes,
            images: item.images,
            barcode: item.barcode,
            tags: item.tags,
            consumptionRate: item.consumptionRate
        )
        
        isLoading = true
        errorMessage = nil
        
        apiService.updateItem(id: itemId, request: request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    if response.success {
                        let updatedItem = response.data
                        self?.items[itemIndex] = updatedItem
                        self?.filterItems()
                    } else {
                        self?.errorMessage = response.message ?? "消耗物品失败"
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func createItem() {
        guard isFormValid else {
            errorMessage = "请填写完整的物品信息"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let request = CreateItemRequest(
            name: itemName.trimmingCharacters(in: .whitespacesAndNewlines),
            category: itemCategory,
            brand: itemBrand.isEmpty ? nil : itemBrand.trimmingCharacters(in: .whitespacesAndNewlines),
            quantity: itemQuantity,
            unit: "个",
            price: itemPrice > 0 ? itemPrice : nil,
            purchaseDate: itemPurchaseDate,
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: itemExpiryDate,
            location: itemLocation?.name ?? "",
            subLocation: itemSubLocation?.name,
            notes: itemNotes.isEmpty ? nil : itemNotes.trimmingCharacters(in: .whitespacesAndNewlines),
            images: itemImages.isEmpty ? nil : itemImages,
            barcode: nil,
            tags: itemTags.isEmpty ? nil : itemTags,
            consumptionRate: nil
        )
        
        apiService.createItem(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    if response.success {
                        let itemData = response.data
                        self?.items.insert(itemData, at: 0)
                        self?.totalItems += 1
                        self?.filterItems()
                        self?.clearForm()
                    } else {
                        self?.errorMessage = response.message ?? "创建物品失败"
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func updateItem(_ item: Item) {
        guard isFormValid else {
            errorMessage = "请填写完整的物品信息"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let request = UpdateItemRequest(
            name: itemName.trimmingCharacters(in: .whitespacesAndNewlines),
            category: itemCategory,
            brand: itemBrand.isEmpty ? nil : itemBrand.trimmingCharacters(in: .whitespacesAndNewlines),
            quantity: itemQuantity,
            unit: "个",
            price: itemPrice > 0 ? itemPrice : nil,
            purchaseDate: itemPurchaseDate,
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: itemExpiryDate,
            location: itemLocation?.name ?? "",
            subLocation: itemSubLocation?.name,
            notes: itemNotes.isEmpty ? nil : itemNotes.trimmingCharacters(in: .whitespacesAndNewlines),
            images: itemImages.isEmpty ? nil : itemImages,
            barcode: nil,
            tags: itemTags.isEmpty ? nil : itemTags,
            consumptionRate: nil
        )
        
        apiService.updateItem(id: item.id, request: request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    if response.success {
                        let itemData = response.data
                        if let index = self?.items.firstIndex(where: { $0.id == item.id }) {
                            self?.items[index] = itemData
                            self?.filterItems()
                            self?.clearForm()
                        }
                    } else {
                        self?.errorMessage = response.message ?? "更新物品失败"
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func deleteItem(_ item: Item) {
        isLoading = true
        errorMessage = nil
        
        apiService.deleteItem(id: item.id)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    if response.success {
                        self?.items.removeAll { $0.id == item.id }
                        self?.totalItems -= 1
                        self?.filterItems()
                    } else {
                        self?.errorMessage = response.message
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func getItem(_ id: String) {
        isLoading = true
        errorMessage = nil
        
        apiService.getItem(id: Int(id) ?? 0)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    if response.success {
                        let itemData = response.data
                        self?.selectedItem = itemData
                        self?.populateForm(with: itemData)
                    } else {
                        self?.errorMessage = response.message ?? "获取物品详情失败"
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Form Management
    func populateForm(with item: Item) {
        itemName = item.name
        // itemDescription = item.description ?? "" // description属性在Item中不存在
        itemCategory = item.category
        itemBrand = item.brand ?? ""
        // itemModel = item.model ?? "" // model属性在Item中不存在
        itemPrice = item.price ?? 0.0
        itemQuantity = item.quantity
        itemStatus = item.status ?? .normal
        itemLocation = nil // TODO: 需要根据item.location字符串查找对应的Location对象
        itemSubLocation = nil // TODO: 需要根据item.subLocation字符串查找对应的SubLocation对象
        itemPurchaseDate = item.purchaseDate ?? Date()
        itemExpiryDate = item.expiryDate
        itemNotes = item.notes ?? ""
        itemTags = item.tags ?? []
        itemImages = item.images ?? []
    }
    
    func clearForm() {
        itemName = ""
        itemDescription = ""
        itemCategory = .food
        itemBrand = ""
        itemModel = ""
        itemPrice = 0.0
        itemQuantity = 1
        itemStatus = .normal
        itemLocation = nil
        itemSubLocation = nil
        itemPurchaseDate = Date()
        itemExpiryDate = nil
        itemNotes = ""
        itemTags = []
        itemImages = []
        
        nameError = nil
        categoryError = nil
        quantityError = nil
        priceError = nil
        errorMessage = nil
    }
    
    // MARK: - Search and Filter Actions
    func clearSearch() {
        searchText = ""
    }
    
    func clearFilters() {
        selectedCategory = nil
        selectedStatus = nil
        sortOption = .nameAsc
    }
    
    func resetFilters() {
        clearSearch()
        clearFilters()
    }
    
    // MARK: - Error Handling
    private func handleError(_ error: NetworkError) {
        switch error {
        case .unauthorized:
            errorMessage = "登录已过期，请重新登录"
        case .serverError(let code, let message):
            if code == 404 {
                errorMessage = "物品不存在"
            } else {
                errorMessage = message ?? "服务器错误"
            }
        case .networkUnavailable:
            errorMessage = "网络连接失败，请检查网络设置"
        case .timeout:
            errorMessage = "请求超时，请重试"
        default:
            errorMessage = error.localizedDescription
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}