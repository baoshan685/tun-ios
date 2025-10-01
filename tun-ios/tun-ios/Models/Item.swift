//
//  Item.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation

// ConsumptionRate is defined in APIService.swift

// MARK: - Item Category Enum
enum ItemCategory: String, CaseIterable, Codable {
    case food = "food"
    case daily = "daily"
    case skincare = "skincare"
    case medicine = "medicine"
    case cleaning = "cleaning"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .food: return "食品"
        case .daily: return "日用品"
        case .skincare: return "护肤品"
        case .medicine: return "药品"
        case .cleaning: return "清洁用品"
        case .other: return "其他"
        }
    }
    
    var icon: String {
        switch self {
        case .food: return "🍎"
        case .daily: return "🧻"
        case .skincare: return "🧴"
        case .medicine: return "💊"
        case .cleaning: return "🧽"
        case .other: return "📦"
        }
    }
    
    var color: String {
        switch self {
        case .food: return "green"
        case .daily: return "blue"
        case .skincare: return "pink"
        case .medicine: return "red"
        case .cleaning: return "purple"
        case .other: return "gray"
        }
    }
}

// MARK: - Item Status Enum
enum ItemStatus: String, CaseIterable, Codable {
    case normal = "normal"
    case expiring = "expiring"
    case expiringSoon = "expiring_soon"
    case expired = "expired"
    case usedUp = "used_up"
    case lowStock = "low_stock"
    
    var displayName: String {
        switch self {
        case .normal: return "正常"
        case .expiring: return "即将过期"
        case .expiringSoon: return "即将过期"
        case .expired: return "已过期"
        case .usedUp: return "已用完"
        case .lowStock: return "库存不足"
        }
    }
    
    var color: String {
        switch self {
        case .normal: return "green"
        case .expiring: return "orange"
        case .expiringSoon: return "orange"
        case .expired: return "red"
        case .usedUp: return "gray"
        case .lowStock: return "red"
        }
    }
    
    var iconName: String {
        switch self {
        case .normal: return "checkmark.circle"
        case .expiring: return "clock"
        case .expiringSoon: return "clock"
        case .expired: return "xmark.circle"
        case .usedUp: return "minus.circle"
        case .lowStock: return "exclamationmark.triangle"
        }
    }
}

// MARK: - AI Recognition Model
struct AIRecognition: Codable, Equatable {
    let confidence: Double
    let originalData: String?
    let isVerified: Bool
}

// MARK: - Auto Consumption Model
struct AutoConsumption: Codable, Equatable {
    let enabled: Bool
    let lastProcessedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case enabled
        case lastProcessedAt = "last_processed_at"
    }
}

// MARK: - Item Model
struct Item: Codable, Identifiable, Equatable {
    let id: Int
    let userId: Int
    let name: String
    let category: ItemCategory
    let brand: String?
    let quantity: Double
    let unit: String
    let price: Double?
    let purchaseDate: Date?
    let productionDate: Date?
    let shelfLife: Int?
    let shelfLifeUnit: String?
    let expiryDate: Date?
    let location: String
    let subLocation: String?
    let notes: String?
    let images: [String]?
    let barcode: String?
    let tags: [String]?
    let consumptionRate: ConsumptionRate?
    let aiRecognition: AIRecognition?
    let autoConsumption: AutoConsumption?
    let isRestocked: Bool?
    let isProcessed: Bool?
    var status: ItemStatus?
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, category, brand, quantity, unit, price, location, notes, images, barcode, tags, status
        case userId = "userId"
        case purchaseDate = "purchaseDate"
        case productionDate = "productionDate"
        case shelfLife = "shelfLife"
        case shelfLifeUnit = "shelfLifeUnit"
        case expiryDate = "expiryDate"
        case subLocation = "subLocation"
        case consumptionRate = "consumptionRate"
        case aiRecognition = "aiRecognition"
        case autoConsumption = "autoConsumption"
        case isRestocked = "isRestocked"
        case isProcessed = "isProcessed"
        case createdAt = "createdAt"
        case updatedAt = "updatedAt"
    }
    
    // Custom decoding to handle string numbers and missing fields
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(Int.self, forKey: .id)
        userId = try container.decode(Int.self, forKey: .userId)
        name = try container.decode(String.self, forKey: .name)
        category = try container.decode(ItemCategory.self, forKey: .category)
        brand = try container.decodeIfPresent(String.self, forKey: .brand)
        
        // Handle quantity that might come as string or number
        if let quantityString = try? container.decode(String.self, forKey: .quantity),
           let quantityDouble = Double(quantityString) {
            quantity = quantityDouble
        } else {
            quantity = try container.decode(Double.self, forKey: .quantity)
        }
        
        unit = try container.decode(String.self, forKey: .unit)
        
        // Handle price that might come as string, number, or null
        if let priceString = try? container.decode(String.self, forKey: .price),
           let priceDouble = Double(priceString) {
            price = priceDouble
        } else {
            price = try container.decodeIfPresent(Double.self, forKey: .price)
        }
        
        purchaseDate = try container.decodeIfPresent(Date.self, forKey: .purchaseDate)
        productionDate = try container.decodeIfPresent(Date.self, forKey: .productionDate)
        shelfLife = try container.decodeIfPresent(Int.self, forKey: .shelfLife)
        shelfLifeUnit = try container.decodeIfPresent(String.self, forKey: .shelfLifeUnit)
        expiryDate = try container.decodeIfPresent(Date.self, forKey: .expiryDate)
        location = try container.decode(String.self, forKey: .location)
        subLocation = try container.decodeIfPresent(String.self, forKey: .subLocation)
        notes = try container.decodeIfPresent(String.self, forKey: .notes)
        images = try container.decodeIfPresent([String].self, forKey: .images)
        barcode = try container.decodeIfPresent(String.self, forKey: .barcode)
        tags = try container.decodeIfPresent([String].self, forKey: .tags)
        consumptionRate = try container.decodeIfPresent(ConsumptionRate.self, forKey: .consumptionRate)
        aiRecognition = try container.decodeIfPresent(AIRecognition.self, forKey: .aiRecognition)
        autoConsumption = try container.decodeIfPresent(AutoConsumption.self, forKey: .autoConsumption)
        isRestocked = try container.decodeIfPresent(Bool.self, forKey: .isRestocked)
        isProcessed = try container.decodeIfPresent(Bool.self, forKey: .isProcessed)
        status = try container.decodeIfPresent(ItemStatus.self, forKey: .status)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }
}


struct UpdateItemRequest: Codable, Equatable {
    let name: String?
    let category: ItemCategory?
    let brand: String?
    let quantity: Double?
    let unit: String?
    let price: Double?
    let purchaseDate: Date?
    let productionDate: Date?
    let shelfLife: Int?
    let shelfLifeUnit: String?
    let expiryDate: Date?
    let location: String?
    let subLocation: String?
    let notes: String?
    let images: [String]?
    let barcode: String?
    let tags: [String]?
    let consumptionRate: ConsumptionRate?
    
    enum CodingKeys: String, CodingKey {
        case name, category, brand, quantity, unit, price, location, notes, images, barcode, tags
        case purchaseDate = "purchaseDate"
        case productionDate = "productionDate"
        case shelfLife = "shelfLife"
        case shelfLifeUnit = "shelfLifeUnit"
        case expiryDate = "expiryDate"
        case subLocation = "subLocation"
        case consumptionRate = "consumptionRate"
    }
}


// MARK: - Item Extension for Initialization
extension Item {
    init(
        id: Int,
        userId: Int,
        name: String,
        category: ItemCategory,
        brand: String?,
        quantity: Double,
        unit: String,
        price: Double?,
        purchaseDate: Date?,
        productionDate: Date?,
        shelfLife: Int?,
        shelfLifeUnit: String?,
        expiryDate: Date?,
        location: String,
        subLocation: String?,
        notes: String?,
        images: [String]?,
        barcode: String?,
        tags: [String]?,
        consumptionRate: ConsumptionRate?,
        aiRecognition: AIRecognition?,
        autoConsumption: AutoConsumption?,
        isRestocked: Bool?,
        isProcessed: Bool?,
        status: ItemStatus?,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.category = category
        self.brand = brand
        self.quantity = quantity
        self.unit = unit
        self.price = price
        self.purchaseDate = purchaseDate
        self.productionDate = productionDate
        self.shelfLife = shelfLife
        self.shelfLifeUnit = shelfLifeUnit
        self.expiryDate = expiryDate
        self.location = location
        self.subLocation = subLocation
        self.notes = notes
        self.images = images
        self.barcode = barcode
        self.tags = tags
        self.consumptionRate = consumptionRate
        self.aiRecognition = aiRecognition
        self.autoConsumption = autoConsumption
        self.isRestocked = isRestocked
        self.isProcessed = isProcessed
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
// MARK: - Items List Response Models
struct PaginationInfo: Codable, Equatable {
    let current: Int
    let count: Int
    let totalItems: Int
    let total: Int
    
    // Computed properties for backward compatibility
    var page: Int { return current }
    var limit: Int { return count } // Use count as limit for compatibility
    var totalPages: Int { return total }
}

struct ItemsListData: Codable, Equatable {
    let items: [Item]
    let pagination: PaginationInfo
}

struct ItemsListResponse: Codable, Equatable {
    let success: Bool
    let data: ItemsListData?
    let message: String?
}
