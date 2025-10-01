//
//  ActivityData.swift
//  tun-ios
//
//  Created by SOLO Coding on 2024/01/24.
//

import Foundation

/// 活动类型枚举
enum ActivityType: String, CaseIterable, Codable {
    case itemAdded = "item_added"
    case itemRemoved = "item_removed"
    case stockUpdated = "stock_updated"
    case orderImported = "order_imported"
    case aiRecognition = "ai_recognition"
    
    var displayName: String {
        switch self {
        case .itemAdded:
            return "添加物品"
        case .itemRemoved:
            return "移除物品"
        case .stockUpdated:
            return "更新库存"
        case .orderImported:
            return "导入订单"
        case .aiRecognition:
            return "AI识别"
        }
    }
}

/// 活动数据模型
struct ActivityData: Identifiable, Codable, Equatable {
    let id: String
    let type: ActivityType
    let title: String
    let description: String
    let timestamp: Date
    let userId: String?
    let itemId: String?
    let metadata: [String: String]?
    
    init(
        id: String = UUID().uuidString,
        type: ActivityType,
        title: String,
        description: String,
        timestamp: Date = Date(),
        userId: String? = nil,
        itemId: String? = nil,
        metadata: [String: String]? = nil
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.description = description
        self.timestamp = timestamp
        self.userId = userId
        self.itemId = itemId
        self.metadata = metadata
    }
}

// MARK: - ActivityData Extensions

extension ActivityData {
    /// 创建添加物品活动
    static func itemAdded(itemName: String, itemId: String? = nil, userId: String? = nil) -> ActivityData {
        return ActivityData(
            type: .itemAdded,
            title: "添加了新物品",
            description: itemName,
            userId: userId,
            itemId: itemId
        )
    }
    
    /// 创建移除物品活动
    static func itemRemoved(itemName: String, itemId: String? = nil, userId: String? = nil) -> ActivityData {
        return ActivityData(
            type: .itemRemoved,
            title: "移除了物品",
            description: itemName,
            userId: userId,
            itemId: itemId
        )
    }
    
    /// 创建库存更新活动
    static func stockUpdated(itemName: String, change: Int, itemId: String? = nil, userId: String? = nil) -> ActivityData {
        let changeText = change > 0 ? "+\(change)" : "\(change)"
        return ActivityData(
            type: .stockUpdated,
            title: "更新了库存",
            description: "\(itemName) 库存 \(changeText)",
            userId: userId,
            itemId: itemId,
            metadata: ["change": "\(change)"]
        )
    }
    
    /// 创建订单导入活动
    static func orderImported(orderCount: Int, userId: String? = nil) -> ActivityData {
        return ActivityData(
            type: .orderImported,
            title: "导入了订单",
            description: "成功导入 \(orderCount) 个订单",
            userId: userId,
            metadata: ["orderCount": "\(orderCount)"]
        )
    }
    
    /// 创建AI识别活动
    static func aiRecognition(itemName: String, confidence: Double? = nil, userId: String? = nil) -> ActivityData {
        var description = "识别到：\(itemName)"
        var metadata: [String: String]? = nil
        
        if let confidence = confidence {
            description += " (置信度: \(Int(confidence * 100))%)"
            metadata = ["confidence": "\(confidence)"]
        }
        
        return ActivityData(
            type: .aiRecognition,
            title: "AI识别完成",
            description: description,
            userId: userId,
            metadata: metadata
        )
    }
}

// MARK: - Sample Data

extension ActivityData {
    /// 示例数据
    static let sampleData: [ActivityData] = [
        .itemAdded(itemName: "iPhone 15 Pro Max 256GB"),
        .stockUpdated(itemName: "MacBook Pro", change: 5),
        .aiRecognition(itemName: "iPad Air", confidence: 0.95),
        .orderImported(orderCount: 12),
        .itemRemoved(itemName: "旧款手机")
    ]
}