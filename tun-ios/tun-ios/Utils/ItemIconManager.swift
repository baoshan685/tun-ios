//
//  ItemIconManager.swift
//  tun-ios
//
//  Created by SOLO Coding on 2025-01-17.
//

import Foundation
import SwiftUI

/// 物品图标管理器
/// 提供基于物品名称的智能图标匹配功能
class ItemIconManager {
    static let shared = ItemIconManager()
    
    private init() {}
    
    // MARK: - 图标数据结构
    struct ItemIcon {
        let name: String
        let color: Color
        let keywords: [String]
        
        init(_ name: String, color: Color = .blue, keywords: [String] = []) {
            self.name = name
            self.color = color
            self.keywords = keywords
        }
    }
    
    // MARK: - 食品类图标映射
    private let foodIcons: [String: ItemIcon] = [
        // 乳制品
        "牛奶": ItemIcon("drop.fill", color: .blue, keywords: ["奶", "milk", "乳"]),
        "酸奶": ItemIcon("drop.circle", color: .blue, keywords: ["酸奶", "yogurt", "乳酸菌"]),
        "奶酪": ItemIcon("square.stack.3d.up", color: .yellow, keywords: ["芝士", "cheese", "奶酪"]),
        "黄油": ItemIcon("circle.fill", color: .yellow, keywords: ["butter", "黄油", "奶油"]),
        
        // 主食
        "大米": ItemIcon("circle.grid.3x3", color: .brown, keywords: ["米", "rice", "粮食"]),
        "面条": ItemIcon("line.3.horizontal", color: .brown, keywords: ["面", "noodle", "意面", "拉面"]),
        "面包": ItemIcon("circle.hexagongrid", color: .brown, keywords: ["bread", "吐司", "面包"]),
        "馒头": ItemIcon("circle.fill", color: .white, keywords: ["包子", "馒头", "steamed"]),
        "饼干": ItemIcon("square.grid.2x2", color: .brown, keywords: ["cookie", "饼干", "曲奇"]),
        
        // 水果
        "苹果": ItemIcon("circle.fill", color: .red, keywords: ["apple", "苹果", "水果"]),
        "香蕉": ItemIcon("oval.fill", color: .yellow, keywords: ["banana", "香蕉", "水果"]),
        "橙子": ItemIcon("circle.fill", color: .orange, keywords: ["orange", "橙", "柑橘"]),
        "葡萄": ItemIcon("circle.grid.2x2.fill", color: .purple, keywords: ["grape", "葡萄", "提子"]),
        "草莓": ItemIcon("heart.fill", color: .red, keywords: ["strawberry", "草莓", "莓"]),
        "西瓜": ItemIcon("circle.fill", color: .green, keywords: ["watermelon", "西瓜", "瓜"]),
        
        // 蔬菜
        "白菜": ItemIcon("leaf.fill", color: .green, keywords: ["菜", "白菜", "蔬菜"]),
        "胡萝卜": ItemIcon("triangle.fill", color: .orange, keywords: ["carrot", "胡萝卜", "萝卜"]),
        "土豆": ItemIcon("oval.fill", color: .brown, keywords: ["potato", "土豆", "马铃薯"]),
        "番茄": ItemIcon("circle.fill", color: .red, keywords: ["tomato", "番茄", "西红柿"]),
        "洋葱": ItemIcon("circle.fill", color: .purple, keywords: ["onion", "洋葱", "葱"]),
        
        // 蛋白质
        "鸡蛋": ItemIcon("oval.fill", color: .yellow, keywords: ["egg", "蛋", "鸡蛋"]),
        "鸡肉": ItemIcon("leaf.fill", color: .brown, keywords: ["chicken", "鸡", "肉"]),
        "猪肉": ItemIcon("square.fill", color: .red, keywords: ["pork", "猪", "肉"]),
        "牛肉": ItemIcon("square.fill", color: .brown, keywords: ["beef", "牛", "肉"]),
        "鱼": ItemIcon("fish.fill", color: .blue, keywords: ["fish", "鱼", "海鲜"]),
        
        // 饮品
        "咖啡": ItemIcon("cup.and.saucer.fill", color: .brown, keywords: ["coffee", "咖啡", "拿铁"]),
        "茶叶": ItemIcon("leaf.fill", color: .green, keywords: ["tea", "茶", "绿茶", "红茶"]),
        "果汁": ItemIcon("drop.fill", color: .orange, keywords: ["juice", "果汁", "饮料"]),
        "可乐": ItemIcon("cylinder.fill", color: .brown, keywords: ["cola", "可乐", "汽水"]),
        "水": ItemIcon("drop.fill", color: .blue, keywords: ["water", "水", "矿泉水"]),
        
        // 零食
        "巧克力": ItemIcon("square.fill", color: .brown, keywords: ["chocolate", "巧克力", "可可"]),
        "薯片": ItemIcon("oval.fill", color: .yellow, keywords: ["chips", "薯片", "零食"]),
        "坚果": ItemIcon("circle.fill", color: .brown, keywords: ["nuts", "坚果", "花生", "核桃"]),
        "糖果": ItemIcon("diamond.fill", color: .pink, keywords: ["candy", "糖", "糖果"]),
        
        // 调料
        "盐": ItemIcon("circle.grid.3x3.fill", color: .white, keywords: ["salt", "盐", "调料"]),
        "糖": ItemIcon("diamond.fill", color: .white, keywords: ["sugar", "糖", "白糖"]),
        "醋": ItemIcon("drop.fill", color: .brown, keywords: ["vinegar", "醋", "调料"]),
        "酱油": ItemIcon("drop.fill", color: .brown, keywords: ["soy", "酱油", "调料"]),
        "油": ItemIcon("drop.fill", color: .yellow, keywords: ["oil", "油", "食用油"])
    ]
    
    // MARK: - 日用品类图标映射
    private let dailyIcons: [String: ItemIcon] = [
        // 个人护理
        "牙刷": ItemIcon("paintbrush.fill", color: .blue, keywords: ["toothbrush", "牙刷", "刷牙"]),
        "牙膏": ItemIcon("tube.fill", color: .green, keywords: ["toothpaste", "牙膏", "刷牙"]),
        "毛巾": ItemIcon("rectangle.fill", color: .blue, keywords: ["towel", "毛巾", "擦拭"]),
        "纸巾": ItemIcon("doc.fill", color: .white, keywords: ["tissue", "纸巾", "餐巾纸"]),
        "洗发水": ItemIcon("drop.fill", color: .blue, keywords: ["shampoo", "洗发", "头发"]),
        "沐浴露": ItemIcon("drop.fill", color: .green, keywords: ["shower", "沐浴", "洗澡"]),
        "肥皂": ItemIcon("oval.fill", color: .pink, keywords: ["soap", "肥皂", "洗手"]),
        "洗手液": ItemIcon("drop.fill", color: .blue, keywords: ["hand", "洗手", "消毒"]),
        
        // 清洁用品
        "洗衣液": ItemIcon("drop.fill", color: .blue, keywords: ["laundry", "洗衣", "清洁"]),
        "洗衣粉": ItemIcon("square.fill", color: .white, keywords: ["powder", "洗衣粉", "清洁"]),
        "垃圾袋": ItemIcon("trash.fill", color: .gray, keywords: ["bag", "垃圾袋", "袋子"]),
        "卫生纸": ItemIcon("doc.fill", color: .white, keywords: ["toilet", "卫生纸", "厕纸"]),
        
        // 生活用品
        "电池": ItemIcon("battery.100", color: .green, keywords: ["battery", "电池", "充电"]),
        "充电器": ItemIcon("cable.connector", color: .black, keywords: ["charger", "充电器", "充电"]),
        "数据线": ItemIcon("cable.connector.horizontal", color: .black, keywords: ["cable", "数据线", "线"]),
        "钥匙": ItemIcon("key.fill", color: .yellow, keywords: ["key", "钥匙", "门"]),
        "雨伞": ItemIcon("umbrella.fill", color: .blue, keywords: ["umbrella", "雨伞", "伞"]),
        "手电筒": ItemIcon("flashlight.on.fill", color: .yellow, keywords: ["flashlight", "手电筒", "照明"]),
        "打火机": ItemIcon("flame.fill", color: .red, keywords: ["lighter", "打火机", "火"]),
        "蜡烛": ItemIcon("flame.fill", color: .orange, keywords: ["candle", "蜡烛", "照明"]),
        
        // 文具
        "笔": ItemIcon("pencil", color: .blue, keywords: ["pen", "笔", "写字"]),
        "纸": ItemIcon("doc.fill", color: .white, keywords: ["paper", "纸", "文档"]),
        "胶带": ItemIcon("circle.fill", color: .gray, keywords: ["tape", "胶带", "粘贴"]),
        "剪刀": ItemIcon("scissors", color: .gray, keywords: ["scissors", "剪刀", "剪切"])
    ]
    
    // MARK: - 护肤品类图标映射
    private let skincareIcons: [String: ItemIcon] = [
        // 基础护肤
        "洗面奶": ItemIcon("drop.fill", color: .blue, keywords: ["cleanser", "洗面奶", "洁面"]),
        "爽肤水": ItemIcon("drop.fill", color: .cyan, keywords: ["toner", "爽肤水", "化妆水"]),
        "面霜": ItemIcon("circle.fill", color: .pink, keywords: ["cream", "面霜", "保湿"]),
        "乳液": ItemIcon("drop.fill", color: .white, keywords: ["lotion", "乳液", "保湿"]),
        "精华": ItemIcon("drop.fill", color: .yellow, keywords: ["serum", "精华", "护肤"]),
        "眼霜": ItemIcon("eye.fill", color: .pink, keywords: ["eye", "眼霜", "眼部"]),
        
        // 防护
        "防晒霜": ItemIcon("sun.max.fill", color: .orange, keywords: ["sunscreen", "防晒", "SPF"]),
        "隔离霜": ItemIcon("shield.fill", color: .blue, keywords: ["primer", "隔离", "妆前"]),
        
        // 彩妆
        "口红": ItemIcon("paintbrush.pointed.fill", color: .red, keywords: ["lipstick", "口红", "唇膏"]),
        "粉底": ItemIcon("circle.fill", color: .brown, keywords: ["foundation", "粉底", "底妆"]),
        "眼影": ItemIcon("eye.fill", color: .purple, keywords: ["eyeshadow", "眼影", "彩妆"]),
        "睫毛膏": ItemIcon("paintbrush.fill", color: .black, keywords: ["mascara", "睫毛膏", "睫毛"]),
        "腮红": ItemIcon("heart.fill", color: .pink, keywords: ["blush", "腮红", "胭脂"]),
        
        // 护理工具
        "化妆棉": ItemIcon("circle.fill", color: .white, keywords: ["cotton", "化妆棉", "卸妆"]),
        "面膜": ItemIcon("face.smiling.fill", color: .green, keywords: ["mask", "面膜", "护理"]),
        "卸妆水": ItemIcon("drop.fill", color: .clear, keywords: ["makeup", "卸妆", "清洁"])
    ]
    
    // MARK: - 药品类图标映射
    private let medicineIcons: [String: ItemIcon] = [
        // 常用药品
        "感冒药": ItemIcon("pills.fill", color: .blue, keywords: ["cold", "感冒", "药片"]),
        "止痛药": ItemIcon("cross.fill", color: .red, keywords: ["pain", "止痛", "头痛"]),
        "退烧药": ItemIcon("thermometer", color: .red, keywords: ["fever", "退烧", "发烧"]),
        "咳嗽药": ItemIcon("lungs.fill", color: .blue, keywords: ["cough", "咳嗽", "止咳"]),
        "胃药": ItemIcon("pills.fill", color: .green, keywords: ["stomach", "胃", "消化"]),
        "维生素": ItemIcon("pills.circle.fill", color: .orange, keywords: ["vitamin", "维生素", "营养"]),
        "钙片": ItemIcon("pills.circle.fill", color: .white, keywords: ["calcium", "钙", "补钙"]),
        
        // 外用药品
        "创可贴": ItemIcon("bandage.fill", color: .brown, keywords: ["bandage", "创可贴", "伤口"]),
        "碘酒": ItemIcon("drop.fill", color: .brown, keywords: ["iodine", "碘酒", "消毒"]),
        "酒精": ItemIcon("drop.fill", color: .clear, keywords: ["alcohol", "酒精", "消毒"]),
        "药膏": ItemIcon("tube.fill", color: .white, keywords: ["ointment", "药膏", "外用"]),
        
        // 医疗器械
        "体温计": ItemIcon("thermometer", color: .red, keywords: ["thermometer", "体温", "发烧"]),
        "血压计": ItemIcon("heart.text.square.fill", color: .red, keywords: ["blood", "血压", "测量"]),
        "血糖仪": ItemIcon("drop.triangle.fill", color: .red, keywords: ["glucose", "血糖", "测糖"]),
        "口罩": ItemIcon("face.dashed.fill", color: .blue, keywords: ["mask", "口罩", "防护"])
    ]
    
    // MARK: - 清洁用品类图标映射
    private let cleaningIcons: [String: ItemIcon] = [
        // 清洁剂
        "洗洁精": ItemIcon("drop.fill", color: .green, keywords: ["dish", "洗洁精", "餐具"]),
        "消毒液": ItemIcon("drop.fill", color: .blue, keywords: ["disinfectant", "消毒", "杀菌"]),
        "漂白剂": ItemIcon("drop.fill", color: .white, keywords: ["bleach", "漂白", "白色"]),
        "玻璃清洁剂": ItemIcon("drop.fill", color: .cyan, keywords: ["glass", "玻璃", "清洁"]),
        "地板清洁剂": ItemIcon("drop.fill", color: .brown, keywords: ["floor", "地板", "清洁"]),
        
        // 清洁工具
        "拖把": ItemIcon("paintbrush.fill", color: .brown, keywords: ["mop", "拖把", "拖地"]),
        "扫帚": ItemIcon("paintbrush.fill", color: .brown, keywords: ["broom", "扫帚", "扫地"]),
        "抹布": ItemIcon("rectangle.fill", color: .gray, keywords: ["cloth", "抹布", "擦拭"]),
        "海绵": ItemIcon("square.fill", color: .yellow, keywords: ["sponge", "海绵", "清洁"]),
        "刷子": ItemIcon("paintbrush.fill", color: .blue, keywords: ["brush", "刷子", "清洁"]),
        "吸尘器": ItemIcon("wind", color: .gray, keywords: ["vacuum", "吸尘器", "清洁"]),
        
        // 垃圾处理
        "垃圾桶": ItemIcon("trash.fill", color: .gray, keywords: ["trash", "垃圾桶", "垃圾"]),
        "垃圾袋": ItemIcon("bag.fill", color: .black, keywords: ["bag", "垃圾袋", "袋子"])
    ]
    
    // MARK: - 其他类图标映射
    private let otherIcons: [String: ItemIcon] = [
        // 电子产品
        "手机": ItemIcon("iphone", color: .black, keywords: ["phone", "手机", "电话"]),
        "电脑": ItemIcon("laptopcomputer", color: .gray, keywords: ["computer", "电脑", "笔记本"]),
        "耳机": ItemIcon("headphones", color: .black, keywords: ["headphones", "耳机", "音频"]),
        "音响": ItemIcon("speaker.fill", color: .black, keywords: ["speaker", "音响", "音箱"]),
        
        // 工具
        "螺丝刀": ItemIcon("screwdriver.fill", color: .gray, keywords: ["screwdriver", "螺丝刀", "工具"]),
        "锤子": ItemIcon("hammer.fill", color: .brown, keywords: ["hammer", "锤子", "工具"]),
        "钳子": ItemIcon("wrench.fill", color: .gray, keywords: ["pliers", "钳子", "工具"]),
        
        // 办公用品
        "文件夹": ItemIcon("folder.fill", color: .blue, keywords: ["folder", "文件夹", "文档"]),
        "计算器": ItemIcon("calculator.fill", color: .gray, keywords: ["calculator", "计算器", "计算"]),
        "订书机": ItemIcon("stapler.fill", color: .gray, keywords: ["stapler", "订书机", "办公"]),
        
        // 其他
        "包": ItemIcon("bag.fill", color: .brown, keywords: ["bag", "包", "背包"]),
        "钱包": ItemIcon("creditcard.fill", color: .brown, keywords: ["wallet", "钱包", "卡包"]),
        "手表": ItemIcon("applewatch", color: .black, keywords: ["watch", "手表", "时间"]),
        "眼镜": ItemIcon("eyeglasses", color: .black, keywords: ["glasses", "眼镜", "视力"])
    ]
    
    // MARK: - 公共方法
    
    /// 根据物品名称和分类获取图标
    /// - Parameters:
    ///   - itemName: 物品名称
    ///   - category: 物品分类
    /// - Returns: SF Symbols图标名称和颜色
    func getIcon(for itemName: String, category: ItemCategory) -> (name: String, color: Color) {
        // 首先尝试精确匹配
        if let icon = findExactMatch(itemName: itemName, category: category) {
            return (icon.name, icon.color)
        }
        
        // 然后尝试关键词匹配
        if let icon = findKeywordMatch(itemName: itemName, category: category) {
            return (icon.name, icon.color)
        }
        
        // 最后返回分类默认图标
        return getCategoryDefaultIcon(category: category)
    }
    
    /// 获取物品的SF Symbols图标名称
    /// - Parameters:
    ///   - itemName: 物品名称
    ///   - category: 物品分类
    /// - Returns: SF Symbols图标名称
    func getIconName(for itemName: String, category: ItemCategory) -> String {
        return getIcon(for: itemName, category: category).name
    }
    
    /// 获取物品图标的颜色
    /// - Parameters:
    ///   - itemName: 物品名称
    ///   - category: 物品分类
    /// - Returns: 图标颜色
    func getIconColor(for itemName: String, category: ItemCategory) -> Color {
        return getIcon(for: itemName, category: category).color
    }
    
    // MARK: - 私有方法
    
    /// 精确匹配物品名称
    private func findExactMatch(itemName: String, category: ItemCategory) -> ItemIcon? {
        let iconMap = getIconMap(for: category)
        return iconMap[itemName]
    }
    
    /// 关键词匹配
    private func findKeywordMatch(itemName: String, category: ItemCategory) -> ItemIcon? {
        let iconMap = getIconMap(for: category)
        
        for (_, icon) in iconMap {
            for keyword in icon.keywords {
                if itemName.contains(keyword) || keyword.contains(itemName) {
                    return icon
                }
            }
        }
        
        return nil
    }
    
    /// 获取分类对应的图标映射
    private func getIconMap(for category: ItemCategory) -> [String: ItemIcon] {
        switch category {
        case .food:
            return foodIcons
        case .daily:
            return dailyIcons
        case .skincare:
            return skincareIcons
        case .medicine:
            return medicineIcons
        case .cleaning:
            return cleaningIcons
        case .other:
            return otherIcons
        }
    }
    
    /// 获取分类默认图标
    private func getCategoryDefaultIcon(category: ItemCategory) -> (name: String, color: Color) {
        switch category {
        case .food:
            return ("fork.knife.circle.fill", .green)
        case .daily:
            return ("house.fill", .blue)
        case .skincare:
            return ("sparkles", .pink)
        case .medicine:
            return ("cross.fill", .red)
        case .cleaning:
            return ("sparkles.rectangle.stack.fill", .purple)
        case .other:
            return ("cube.box.fill", .gray)
        }
    }
}

// MARK: - 扩展：便捷方法
extension Item {
    /// 获取物品的SF Symbols图标名称
    var iconName: String {
        return ItemIconManager.shared.getIconName(for: name, category: category)
    }
    
    /// 获取物品图标的颜色
    var iconColor: Color {
        return ItemIconManager.shared.getIconColor(for: name, category: category)
    }
}