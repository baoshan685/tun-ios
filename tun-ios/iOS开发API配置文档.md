# iOS客户端开发 - API配置文档

## 📡 服务器配置

### 基础信息
- **服务器地址**: `https://t.3i0.cn`
- **API基础路径**: `/api`
- **认证方式**: JWT Bearer Token
- **数据格式**: JSON

### 生产环境配置
```swift
// iOS生产环境配置
struct APIConfig {
    static let baseURL = "https://t.3i0.cn/api"
    
    static let timeout: TimeInterval = 30.0
    static let maxRetries = 3
}

// 本地开发配置（可选）
// static let baseURL = "http://localhost:3000/api"
```

---

## 🔐 认证系统 API

### 1. 获取验证码
```http
GET /api/auth/captcha
```
**响应**:
```json
{
  "captchaId": "uuid-string",
  "captchaImage": "data:image/png;base64,..."
}
```

### 2. 用户注册
```http
POST /api/auth/register
Content-Type: application/json

{
  "username": "string (3-30字符)",
  "email": "string (有效邮箱)",
  "password": "string (最少6字符)",
  "captcha": "string (4字符，可选)",
  "captchaId": "string (可选)"
}
```
**响应**:
```json
{
  "success": true,
  "message": "注册成功",
  "data": {
    "user": {
      "id": 1,
      "username": "testuser",
      "email": "test@example.com",
      "role": "user",
      "createdAt": "2025-01-01T00:00:00.000Z"
    },
    "token": "jwt-token-string"
  }
}
```

### 3. 用户登录
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "string (用户名或邮箱)",
  "password": "string",
  "captcha": "string (可选)",
  "captchaId": "string (可选)"
}
```
**响应**:
```json
{
  "success": true,
  "message": "登录成功",
  "data": {
    "user": {
      "id": 1,
      "username": "testuser",
      "email": "test@example.com",
      "role": "user"
    },
    "token": "jwt-token-string"
  }
}
```

### 4. 获取当前用户信息
```http
GET /api/auth/me
Authorization: Bearer <token>
```

### 5. 刷新Token
```http
POST /api/auth/refresh
Authorization: Bearer <refresh-token>
```

### 6. 用户登出
```http
POST /api/auth/logout
Authorization: Bearer <token>
```

---

## 📦 物品管理 API

### 1. 获取物品列表
```http
GET /api/items?page=1&limit=20&sortBy=createdAt&sortOrder=desc&category=food&status=normal&location=厨房&search=牛奶
Authorization: Bearer <token>
```
**查询参数**:
- `page`: 页码 (默认: 1)
- `limit`: 每页数量 (默认: 20)
- `sortBy`: 排序字段 (createdAt, name, expiryDate等)
- `sortOrder`: 排序方向 (asc, desc)
- `category`: 分类筛选 (food, daily, skincare, medicine, cleaning, other)
- `status`: 状态筛选 (normal, expiring, expired, low_stock)
- `location`: 位置筛选
- `search`: 搜索关键词

**响应**:
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "name": "牛奶",
        "category": "food",
        "brand": "蒙牛",
        "quantity": 2,
        "unit": "瓶",
        "price": 15.8,
        "purchaseDate": "2025-01-01",
        "expiryDate": "2025-01-15",
        "location": "厨房",
        "subLocation": "冰箱",
        "status": "normal",
        "images": ["url1", "url2"],
        "consumptionRate": {
          "quantity": 1,
          "period": 2,
          "unit": "天"
        },
        "createdAt": "2025-01-01T00:00:00.000Z",
        "updatedAt": "2025-01-01T00:00:00.000Z"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "totalPages": 5,
      "totalItems": 100,
      "hasNext": true,
      "hasPrev": false
    }
  }
}
```

### 2. 获取单个物品详情
```http
GET /api/items/{id}
Authorization: Bearer <token>
```

### 3. 添加新物品
```http
POST /api/items
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "牛奶",
  "category": "food",
  "brand": "蒙牛",
  "quantity": 2,
  "unit": "瓶",
  "price": 15.8,
  "purchaseDate": "2025-01-01",
  "expiryDate": "2025-01-15",
  "location": "厨房",
  "subLocation": "冰箱",
  "notes": "备注信息",
  "images": ["image-url-1", "image-url-2"],
  "consumptionRate": {
    "quantity": 1,
    "period": 2,
    "unit": "天"
  }
}
```

### 4. 更新物品信息
```http
PUT /api/items/{id}
Authorization: Bearer <token>
Content-Type: application/json

{
  "quantity": 1,
  "notes": "已使用一瓶"
}
```

### 5. 删除物品
```http
DELETE /api/items/{id}
Authorization: Bearer <token>
```

### 6. 批量添加物品
```http
POST /api/items/batch
Authorization: Bearer <token>
Content-Type: application/json

{
  "items": [
    {
      "name": "物品1",
      "category": "food",
      "quantity": 1
    },
    {
      "name": "物品2",
      "category": "daily",
      "quantity": 2
    }
  ]
}
```

### 7. 记录使用情况
```http
POST /api/items/{id}/usage
Authorization: Bearer <token>
Content-Type: application/json

{
  "quantity": 1,
  "notes": "今天使用了1瓶"
}
```

### 8. 获取使用记录
```http
GET /api/items/{id}/usage?page=1&limit=10
Authorization: Bearer <token>
```

### 9. 获取统计概览
```http
GET /api/items/stats/overview
Authorization: Bearer <token>
```
**响应**:
```json
{
  "success": true,
  "data": {
    "total": 150,
    "normal": 120,
    "expiring": 20,
    "expired": 5,
    "lowStock": 15,
    "categories": {
      "food": 80,
      "daily": 40,
      "skincare": 20,
      "medicine": 10
    },
    "totalValue": 2580.50
  }
}
```

---

## 🤖 AI识别 API

### 1. 图像识别（智谱AI）
```http
POST /api/ai/recognize
Authorization: Bearer <token>
Content-Type: multipart/form-data

image: <图片文件>
```
**响应**:
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "name": "蒙牛纯牛奶",
        "category": "food",
        "brand": "蒙牛",
        "price": 15.8,
        "quantity": 1,
        "unit": "瓶",
        "location": "厨房",
        "confidence": 0.95,
        "expiryDays": 15,
        "purchaseDate": "2025-01-01",
        "expiryDate": "2025-01-16",
        "consumptionRate": {
          "quantity": 1,
          "period": 2,
          "unit": "天"
        }
      }
    ]
  }
}
```

### 2. 实物识别（豆包AI）
```http
POST /api/ai/photo-recognize
Authorization: Bearer <token>
Content-Type: multipart/form-data

image: <图片文件>
```

### 3. 文本识别
```http
POST /api/ai/recognize-text
Authorization: Bearer <token>
Content-Type: application/json

{
  "text": "蒙牛纯牛奶 250ml 2瓶 15.8元 2025-01-01购买 2025-01-16过期"
}
```

### 4. AI服务状态
```http
GET /api/ai/status
Authorization: Bearer <token>
```
**响应**:
```json
{
  "success": true,
  "data": {
    "aiService": {
      "available": true,
      "model": "glm-4.5v",
      "provider": "zhipu",
      "features": ["image_recognition", "text_recognition"]
    },
    "lastCheck": "2025-01-01T00:00:00.000Z"
  }
}
```

---

## 📍 位置管理 API

### 1. 获取位置列表
```http
GET /api/locations
Authorization: Bearer <token>
```
**响应**:
```json
{
  "success": true,
  "data": {
    "locations": [
      {
        "id": 1,
        "name": "厨房",
        "description": "厨房区域",
        "icon": "🍳",
        "subLocations": [
          {
            "id": 1,
            "name": "冰箱",
            "description": "冰箱内部"
          },
          {
            "id": 2,
            "name": "橱柜",
            "description": "厨房橱柜"
          }
        ]
      }
    ]
  }
}
```

### 2. 添加位置
```http
POST /api/locations
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "书房",
  "description": "学习工作区域",
  "icon": "📚"
}
```

### 3. 添加子位置
```http
POST /api/locations/{locationId}/sub-locations
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "书桌",
  "description": "书桌区域"
}
```

---

## 📊 分类管理 API

### 1. 获取分类列表
```http
GET /api/categories
```
**响应**:
```json
{
  "success": true,
  "data": {
    "categories": [
      {
        "id": "food",
        "name": "食品",
        "icon": "🍎",
        "color": "#ff6b6b",
        "description": "食品饮料类"
      },
      {
        "id": "daily",
        "name": "日用品",
        "icon": "🧴",
        "color": "#4ecdc4",
        "description": "日常用品"
      }
    ]
  }
}
```

---

## 👤 用户管理 API

### 1. 获取用户资料
```http
GET /api/users/profile
Authorization: Bearer <token>
```

### 2. 更新用户资料
```http
PUT /api/users/profile
Authorization: Bearer <token>
Content-Type: application/json

{
  "username": "newusername",
  "profile": {
    "nickname": "我的昵称",
    "bio": "个人简介"
  },
  "preferences": {
    "language": "zh-CN",
    "theme": "dark"
  }
}
```

### 3. 修改密码
```http
PUT /api/users/password
Authorization: Bearer <token>
Content-Type: application/json

{
  "currentPassword": "oldpassword",
  "newPassword": "newpassword",
  "confirmPassword": "newpassword"
}
```

---

## 🔧 系统API

### 1. 健康检查
```http
GET /health
```
**响应**:
```json
{
  "status": "OK",
  "timestamp": "2025-01-01T00:00:00.000Z",
  "uptime": 3600,
  "environment": "development",
  "memory": {
    "rss": 50331648,
    "heapTotal": 20971520,
    "heapUsed": 15728640
  }
}
```

---

## 📱 iOS Swift 网络层实现

### 基础网络服务
```swift
import Foundation
import Combine

class APIService: ObservableObject {
    static let shared = APIService()
    
    private let baseURL = "http://your-server-ip:3001/api"
    private let session = URLSession.shared
    
    private init() {}
    
    // 通用请求方法
    func request<T: Codable>(
        endpoint: String,
        method: HTTPMethod = .GET,
        body: Data? = nil,
        headers: [String: String] = [:]
    ) -> AnyPublisher<T, APIError> {
        guard let url = URL(string: baseURL + endpoint) else {
            return Fail(error: APIError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.httpBody = body
        
        // 设置默认头部
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        // 添加认证头部
        if let token = TokenManager.shared.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // 添加自定义头部
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    return APIError.decodingError
                } else {
                    return APIError.networkError(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    // 文件上传方法
    func uploadImage(
        _ image: UIImage,
        to endpoint: String
    ) -> AnyPublisher<AIRecognitionResponse, APIError> {
        guard let url = URL(string: baseURL + endpoint),
              let imageData = image.jpegData(compressionQuality: 0.8) else {
            return Fail(error: APIError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if let token = TokenManager.shared.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: AIRecognitionResponse.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    return APIError.decodingError
                } else {
                    return APIError.networkError(error)
                }
            }
            .eraseToAnyPublisher()
    }
}

// HTTP方法枚举
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
}

// API错误类型
enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError
    case unauthorized
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的URL"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .decodingError:
            return "数据解析错误"
        case .unauthorized:
            return "未授权访问"
        case .serverError(let message):
            return "服务器错误: \(message)"
        }
    }
}
```

### Token管理
```swift
import Foundation
import Security

class TokenManager: ObservableObject {
    static let shared = TokenManager()
    
    @Published var accessToken: String?
    @Published var isAuthenticated: Bool = false
    
    private let accessTokenKey = "access_token"
    private let refreshTokenKey = "refresh_token"
    
    private init() {
        loadTokens()
    }
    
    func saveTokens(accessToken: String, refreshToken: String? = nil) {
        self.accessToken = accessToken
        self.isAuthenticated = true
        
        // 保存到Keychain
        saveToKeychain(key: accessTokenKey, value: accessToken)
        if let refreshToken = refreshToken {
            saveToKeychain(key: refreshTokenKey, value: refreshToken)
        }
    }
    
    func clearTokens() {
        self.accessToken = nil
        self.isAuthenticated = false
        
        // 从Keychain删除
        deleteFromKeychain(key: accessTokenKey)
        deleteFromKeychain(key: refreshTokenKey)
    }
    
    private func loadTokens() {
        if let token = loadFromKeychain(key: accessTokenKey) {
            self.accessToken = token
            self.isAuthenticated = true
        }
    }
    
    // Keychain操作方法
    private func saveToKeychain(key: String, value: String) {
        let data = value.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    private func loadFromKeychain(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let string = String(data: data, encoding: .utf8) {
            return string
        }
        
        return nil
    }
    
    private func deleteFromKeychain(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}
```

---

## 🚀 快速开始

### 1. 服务器配置
1. 确保服务器运行在 `http://your-server-ip:3001`
2. CORS已配置支持iOS开发
3. 所有API端点已启用

### 2. iOS项目配置
1. 在iOS项目中配置API基础URL
2. 实现网络层和Token管理
3. 添加必要的权限（相机、网络等）

### 3. 测试连接
```swift
// 测试健康检查
APIService.shared.request<HealthResponse>(endpoint: "/health")
    .sink(
        receiveCompletion: { completion in
            switch completion {
            case .finished:
                print("✅ 服务器连接正常")
            case .failure(let error):
                print("❌ 服务器连接失败: \(error)")
            }
        },
        receiveValue: { response in
            print("服务器状态: \(response.status)")
        }
    )
    .store(in: &cancellables)
```

---

## 📝 注意事项

1. **认证**: 除了健康检查和部分公开API，所有请求都需要JWT Token
2. **错误处理**: 统一的错误响应格式，包含success字段和message
3. **分页**: 列表API支持分页，使用page和limit参数
4. **文件上传**: 使用multipart/form-data格式
5. **CORS**: 已配置支持iOS开发环境
6. **超时**: 建议设置30秒请求超时
7. **重试**: 网络失败时建议重试3次

---

**文档更新时间**: 2025年1月  
**API版本**: v1.0  
**服务器版本**: Node.js + Express