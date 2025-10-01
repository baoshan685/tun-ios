//
//  AIRecognition.swift
//  tun-ios
//
//  Created by Assistant on 2025-01-17.
//

import Foundation
import UIKit

// MARK: - AI Recognition Types
enum AIRecognitionType: String, CaseIterable, Codable {
    case product = "product"
    case text = "text"
    case barcode = "barcode"
    case receipt = "receipt"
}

enum BatchProcessingStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
}

struct BatchProcessingItem: Identifiable, Codable {
    let id = UUID()
    let index: Int
    let imageData: Data?
    var status: BatchProcessingStatus
    var result: AIRecognitionResult?
    
    enum CodingKeys: String, CodingKey {
        case index, status, result
    }
    
    init(index: Int, imageData: Data? = nil, status: BatchProcessingStatus = .pending) {
        self.index = index
        self.imageData = imageData
        self.status = status
        self.result = nil
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        index = try container.decode(Int.self, forKey: .index)
        status = try container.decode(BatchProcessingStatus.self, forKey: .status)
        result = try container.decodeIfPresent(AIRecognitionResult.self, forKey: .result)
        imageData = nil // 不从解码中恢复图片数据
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(index, forKey: .index)
        try container.encode(status, forKey: .status)
        try container.encodeIfPresent(result, forKey: .result)
    }
}

// AIRecognitionResult is defined in APIService.swift

// AIRecognitionRequest, AIRecognitionOptions, AIRecognitionResponse, AIRecognitionResponseData,
// APIUsageInfo, AIServiceStatusResponse, AIServiceStatus are defined in APIService.swift


// MARK: - Text Recognition Models
struct TextRecognitionRequest: Codable {
    let text: String
    let context: String?
}

struct TextRecognitionResponse: Codable {
    let success: Bool
    let data: TextRecognitionData?
    let message: String?
    let error: String?
}

struct TextRecognitionData: Codable {
    let result: AIRecognitionResult
    let confidence: Double
    let extractedInfo: [String: String]?

    enum CodingKeys: String, CodingKey {
        case result, confidence
        case extractedInfo = "extracted_info"
    }
    
    // 添加自定义初始化方法
    init(result: AIRecognitionResult, confidence: Double, extractedInfo: [String: String]? = nil) {
        self.result = result
        self.confidence = confidence
        self.extractedInfo = extractedInfo
    }
}

// MARK: - Dynamic Coding Keys
struct DynamicCodingKeys: CodingKey {
    var stringValue: String
    var intValue: Int?
    
    init?(stringValue: String) {
        self.stringValue = stringValue
    }
    
    init?(intValue: Int) {
        self.intValue = intValue
        self.stringValue = "\(intValue)"
    }
}

