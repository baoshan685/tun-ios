//
//  Location.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation

// MARK: - Location Model
struct Location: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let description: String?
    let icon: String?
    let color: String?
    let isDefault: Bool
    let sortOrder: Int
    let createdAt: Date
    let updatedAt: Date
    let subLocations: [SubLocation]?
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, icon, color
        case isDefault = "is_default"
        case sortOrder = "sort_order"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case subLocations = "sub_locations"
    }
}

// MARK: - SubLocation Model
struct SubLocation: Codable, Identifiable, Equatable {
    let id: Int
    let locationId: Int
    let name: String
    let description: String?
    let icon: String?
    let color: String?
    let sortOrder: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, icon, color
        case locationId = "location_id"
        case sortOrder = "sort_order"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Location Request Models
struct CreateLocationRequest: Codable {
    let name: String
    let description: String?
    let icon: String?
    let color: String?
    let isDefault: Bool?
    let sortOrder: Int?
    
    enum CodingKeys: String, CodingKey {
        case name, description, icon, color
        case isDefault = "is_default"
        case sortOrder = "sort_order"
    }
}

struct UpdateLocationRequest: Codable {
    let name: String?
    let description: String?
    let icon: String?
    let color: String?
    let isDefault: Bool?
    let sortOrder: Int?
    
    enum CodingKeys: String, CodingKey {
        case name, description, icon, color
        case isDefault = "is_default"
        case sortOrder = "sort_order"
    }
}

struct CreateSubLocationRequest: Codable {
    let locationId: Int
    let name: String
    let description: String?
    let icon: String?
    let color: String?
    let sortOrder: Int?
    
    enum CodingKeys: String, CodingKey {
        case name, description, icon, color
        case locationId = "location_id"
        case sortOrder = "sort_order"
    }
}

struct UpdateSubLocationRequest: Codable {
    let name: String?
    let description: String?
    let icon: String?
    let color: String?
    let sortOrder: Int?
    
    enum CodingKeys: String, CodingKey {
        case name, description, icon, color
        case sortOrder = "sort_order"
    }
}

// MARK: - Location Response Models
struct LocationsResponse: Codable {
    let success: Bool
    let data: [Location]
    let message: String?
}

struct LocationResponse: Codable {
    let success: Bool
    let data: LocationData?
    let message: String?
}

struct LocationData: Codable {
    let location: Location
}

struct SubLocationResponse: Codable {
    let success: Bool
    let data: SubLocationData?
    let message: String?
}

struct SubLocationData: Codable {
    let subLocation: SubLocation
    
    enum CodingKeys: String, CodingKey {
        case subLocation = "sub_location"
    }
}

// MARK: - Category Model
struct Category: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String?
    let icon: String?
    let color: String?
    let parentId: Int?
    let sortOrder: Int
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
    let children: [Category]?
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, icon, color, children
        case parentId = "parent_id"
        case sortOrder = "sort_order"
        case isActive = "is_active"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - Category Request Models
struct CreateCategoryRequest: Codable {
    let name: String
    let description: String?
    let icon: String?
    let color: String?
    let parentId: Int?
    let sortOrder: Int?
    let isActive: Bool?
    
    enum CodingKeys: String, CodingKey {
        case name, description, icon, color
        case parentId = "parent_id"
        case sortOrder = "sort_order"
        case isActive = "is_active"
    }
}

struct UpdateCategoryRequest: Codable {
    let name: String?
    let description: String?
    let icon: String?
    let color: String?
    let parentId: Int?
    let sortOrder: Int?
    let isActive: Bool?
    
    enum CodingKeys: String, CodingKey {
        case name, description, icon, color
        case parentId = "parent_id"
        case sortOrder = "sort_order"
        case isActive = "is_active"
    }
}

// MARK: - Category Response Models
struct CategoriesResponse: Codable {
    let success: Bool
    let data: [Category]
    let message: String?
}

struct CategoryResponse: Codable {
    let success: Bool
    let data: CategoryData?
    let message: String?
}

struct CategoryData: Codable {
    let category: Category
}

// MARK: - Common Response Models
struct DeleteResponse: Codable {
    let success: Bool
    let message: String?
}

struct ErrorResponse: Codable {
    let success: Bool
    let message: String
    let error: String?
    let details: [String]?
}