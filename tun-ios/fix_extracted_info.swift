// 修复extractedInfo类型问题
import Foundation

// 创建修复后的TextRecognitionData结构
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
