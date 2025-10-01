//
//  User.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation

// MARK: - User Model
struct User: Codable, Identifiable {
    let id: Int
    let username: String
    let email: String
    let role: String
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date?
    let lastLoginAt: Date?
    let avatar: String?
    
    // Computed property for backward compatibility
    var isAdmin: Bool {
        return role == "admin"
    }
    
    enum CodingKeys: String, CodingKey {
        case id, username, email, role, avatar
        case isActive = "isActive"
        case createdAt = "createdAt"
        case updatedAt = "updatedAt"
        case lastLoginAt = "lastLoginAt"
    }
    
    // 自定义解码器来处理字段映射
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(Int.self, forKey: .id)
        username = try container.decode(String.self, forKey: .username)
        email = try container.decode(String.self, forKey: .email)
        role = try container.decode(String.self, forKey: .role)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        avatar = try container.decodeIfPresent(String.self, forKey: .avatar)
        
        // 处理日期字段
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        // 创建一个不带毫秒的日期格式化器作为备选
        let backupDateFormatter = ISO8601DateFormatter()
        backupDateFormatter.formatOptions = [.withInternetDateTime]
        
        // 解析 createdAt
        if let createdAtString = try? container.decode(String.self, forKey: .createdAt) {
            if let date = dateFormatter.date(from: createdAtString) {
                createdAt = date
            } else if let date = backupDateFormatter.date(from: createdAtString) {
                createdAt = date
            } else {
                createdAt = Date()
            }
        } else {
            createdAt = Date()
        }
        
        // 解析 updatedAt
        if let updatedAtString = try? container.decode(String.self, forKey: .updatedAt),
           let date = dateFormatter.date(from: updatedAtString) ?? backupDateFormatter.date(from: updatedAtString) {
            updatedAt = date
        } else {
            updatedAt = nil
        }
        
        // 解析 lastLoginAt
        if let lastLoginAtString = try? container.decode(String.self, forKey: .lastLoginAt),
           let date = dateFormatter.date(from: lastLoginAtString) ?? backupDateFormatter.date(from: lastLoginAtString) {
            lastLoginAt = date
        } else {
            lastLoginAt = nil
        }
    }
}

// MARK: - Authentication Models
struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct RegisterRequest: Codable {
    let username: String
    let email: String
    let password: String
}

// MARK: - API Response Models
struct AuthResponse: Codable {
    let success: Bool
    let message: String?
    let data: AuthData?
}

struct AuthData: Codable {
    let user: User
    let token: String
    let refreshToken: String?
    let expiresIn: Int?
    
    enum CodingKeys: String, CodingKey {
        case user, token
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
    }
    
    // 自定义解码器来处理可能缺失的字段
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        user = try container.decode(User.self, forKey: .user)
        token = try container.decode(String.self, forKey: .token)
        refreshToken = try container.decodeIfPresent(String.self, forKey: .refreshToken)
        expiresIn = try container.decodeIfPresent(Int.self, forKey: .expiresIn)
    }
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
    
    enum CodingKeys: String, CodingKey {
        case refreshToken = "refresh_token"
    }
}

// MARK: - Captcha Models
struct CaptchaResponse: Codable {
    let success: Bool
    let data: CaptchaData?
    let message: String?
}

struct CaptchaData: Codable {
    let captchaId: String
    let captchaImage: String
}