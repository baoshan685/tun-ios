# API详细调用说明文档

## 📋 基础信息

### 服务器地址
- **开发环境**：`http://localhost:3001`
- **内网访问**：`http://211.159.179.141:3001`
- **生产环境**：`https://t.3i0.cn`

### API基础路径
所有API请求都需要在基础URL后添加 `/api` 前缀：
- 完整格式：`{服务器地址}/api/{模块}/{端点}`
- 示例：`http://211.159.179.141:3001/api/auth/login`

### 通用请求头
```http
Content-Type: application/json
Authorization: Bearer {JWT_TOKEN}  # 需要认证的接口
```

---

## 🔐 认证模块 (`/api/auth`)

### 1. 获取验证码
```http
GET /api/auth/captcha
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/auth/captcha"
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "captchaId": "uuid-string",
    "captchaImage": "data:image/svg+xml;base64,..."
  }
}
```

### 2. 用户注册
```http
POST /api/auth/register
```

**请求参数：**
```json
{
  "username": "用户名",
  "email": "邮箱地址",
  "password": "密码",
  "captcha": "验证码",
  "captchaId": "验证码ID"
}
```

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/auth/register" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "captcha": "ABCD",
    "captchaId": "uuid-string"
  }'
```

### 3. 用户登录
```http
POST /api/auth/login
```

**请求参数：**
```json
{
  "username": "用户名或邮箱",
  "password": "密码",
  "captcha": "验证码",
  "captchaId": "验证码ID"
}
```

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "password123",
    "captcha": "ABCD",
    "captchaId": "uuid-string"
  }'
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "username": "testuser",
      "email": "test@example.com"
    }
  }
}
```

### 4. 获取用户信息
```http
GET /api/auth/me
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/auth/me" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 5. 刷新Token
```http
POST /api/auth/refresh
```

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/auth/refresh" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 6. 用户登出
```http
POST /api/auth/logout
```

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/auth/logout" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## 📦 物品管理模块 (`/api/items`)

### 1. 获取物品列表
```http
GET /api/items
```

**查询参数：**
- `page`: 页码（默认1）
- `limit`: 每页数量（默认10）
- `search`: 搜索关键词
- `category`: 分类ID
- `location`: 位置ID
- `status`: 状态（active/expired/low_stock）
- `sort`: 排序字段（name/created_at/expiry_date）
- `order`: 排序方向（asc/desc）

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/items?page=1&limit=10&search=苹果&category=1" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "name": "苹果",
        "description": "新鲜苹果",
        "quantity": 10,
        "unit": "个",
        "category": "水果",
        "location": "冰箱",
        "expiry_date": "2024-01-15",
        "created_at": "2024-01-01T00:00:00.000Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 10,
      "total": 1,
      "pages": 1
    }
  }
}
```

### 2. 添加新物品
```http
POST /api/items
```

**请求参数：**
```json
{
  "name": "物品名称",
  "description": "物品描述",
  "quantity": 数量,
  "unit": "单位",
  "category_id": 分类ID,
  "location_id": 位置ID,
  "sublocation_id": 子位置ID,
  "expiry_date": "过期日期",
  "purchase_date": "购买日期",
  "price": 价格,
  "brand": "品牌",
  "barcode": "条形码",
  "image_url": "图片URL"
}
```

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/items" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "name": "苹果",
    "description": "新鲜红苹果",
    "quantity": 5,
    "unit": "个",
    "category_id": 1,
    "location_id": 1,
    "expiry_date": "2024-02-01"
  }'
```

### 3. 获取物品详情
```http
GET /api/items/{id}
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/items/1" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 4. 更新物品信息
```http
PUT /api/items/{id}
```

**请求示例：**
```bash
curl -X PUT "http://211.159.179.141:3001/api/items/1" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "name": "红苹果",
    "quantity": 8
  }'
```

### 5. 删除物品
```http
DELETE /api/items/{id}
```

**请求示例：**
```bash
curl -X DELETE "http://211.159.179.141:3001/api/items/1" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 6. 批量操作
```http
POST /api/items/batch
```

**请求参数：**
```json
{
  "action": "delete|update",
  "items": [1, 2, 3],
  "data": {
    "category_id": 2
  }
}
```

### 7. 统计概览
```http
GET /api/items/stats/overview
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/items/stats/overview" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 8. 记录使用
```http
POST /api/items/{id}/usage
```

**请求参数：**
```json
{
  "quantity": 使用数量,
  "notes": "使用备注"
}
```

### 9. 使用历史
```http
GET /api/items/{id}/usage
```

---

## 🤖 AI识别模块 (`/api/ai`)

### 1. 图片识别
```http
POST /api/ai/recognize
```

**请求参数（multipart/form-data）：**
- `image`: 图片文件
- `type`: 识别类型（可选）

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/ai/recognize" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "image=@/path/to/image.jpg"
```

**响应示例：**
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "name": "苹果",
        "confidence": 0.95,
        "category": "水果",
        "description": "红色苹果"
      }
    ],
    "processing_time": 1.2
  }
}
```

### 2. 照片识别
```http
POST /api/ai/photo-recognize
```

### 3. 实物识别
```http
POST /api/ai/physical-recognize
```

### 4. 多商品识别
```http
POST /api/ai/multi-recognize
```

### 5. AI服务状态
```http
GET /api/ai/status
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/ai/status" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## 📍 位置管理模块 (`/api/locations`)

### 1. 获取位置列表
```http
GET /api/locations
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/locations" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

**响应示例：**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "冰箱",
      "description": "厨房冰箱",
      "type": "storage",
      "sublocations": [
        {
          "id": 1,
          "name": "冷藏室",
          "description": "冰箱冷藏室"
        }
      ]
    }
  ]
}
```

### 2. 添加位置
```http
POST /api/locations
```

**请求参数：**
```json
{
  "name": "位置名称",
  "description": "位置描述",
  "type": "位置类型"
}
```

**请求示例：**
```bash
curl -X POST "http://211.159.179.141:3001/api/locations" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -d '{
    "name": "储物柜",
    "description": "客厅储物柜",
    "type": "storage"
  }'
```

### 3. 更新位置
```http
PUT /api/locations/{id}
```

### 4. 删除位置
```http
DELETE /api/locations/{id}
```

### 5. 获取子位置
```http
GET /api/locations/{id}/sublocations
```

### 6. 添加子位置
```http
POST /api/locations/{id}/sublocations
```

**请求参数：**
```json
{
  "name": "子位置名称",
  "description": "子位置描述"
}
```

---

## 🏷️ 分类管理模块 (`/api/categories`)

### 1. 获取分类列表
```http
GET /api/categories
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/categories" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 2. 添加分类
```http
POST /api/categories
```

**请求参数：**
```json
{
  "name": "分类名称",
  "description": "分类描述",
  "color": "#FF5733"
}
```

### 3. 更新分类
```http
PUT /api/categories/{id}
```

### 4. 删除分类
```http
DELETE /api/categories/{id}
```

---

## 👤 用户管理模块 (`/api/users`)

### 1. 获取用户资料
```http
GET /api/users/profile
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/users/profile" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

### 2. 更新用户资料
```http
PUT /api/users/profile
```

**请求参数：**
```json
{
  "username": "新用户名",
  "email": "新邮箱",
  "phone": "手机号",
  "avatar": "头像URL"
}
```

### 3. 修改密码
```http
PUT /api/users/password
```

**请求参数：**
```json
{
  "currentPassword": "当前密码",
  "newPassword": "新密码"
}
```

### 4. 用户统计
```http
GET /api/users/stats
```

### 5. 上传头像
```http
POST /api/users/avatar
```

**请求参数（multipart/form-data）：**
- `avatar`: 头像文件

---

## ⚙️ 管理员模块 (`/api/admin`)

### 1. 用户管理
```http
GET /api/admin/users
POST /api/admin/users
PUT /api/admin/users/{id}
DELETE /api/admin/users/{id}
```

### 2. 系统设置
```http
GET /api/admin/settings
PUT /api/admin/settings
```

### 3. API密钥管理
```http
GET /api/admin/api-keys
POST /api/admin/api-keys
DELETE /api/admin/api-keys/{id}
```

---

## 📊 监控模块 (`/api/monitoring`)

### 1. 监控概览
```http
GET /api/monitoring/overview
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/api/monitoring/overview" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## 📈 AI使用统计 (`/api/ai-usage`)

### 1. 使用统计查询
```http
GET /api/ai-usage/stats
```

**查询参数：**
- `startDate`: 开始日期
- `endDate`: 结束日期
- `type`: 统计类型

---

## 🔄 自动消耗模块 (`/api/auto-consumption`)

### 1. 获取消耗规则
```http
GET /api/auto-consumption/rules
```

### 2. 创建消耗规则
```http
POST /api/auto-consumption/rules
```

### 3. 更新消耗规则
```http
PUT /api/auto-consumption/rules/{id}
```

### 4. 删除消耗规则
```http
DELETE /api/auto-consumption/rules/{id}
```

---

## 🌐 公共接口 (`/api/public`)

### 1. 健康检查
```http
GET /health
```

**请求示例：**
```bash
curl -X GET "http://211.159.179.141:3001/health"
```

**响应示例：**
```json
{
  "status": "OK",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "uptime": 3600,
  "environment": "production",
  "memory": {
    "used": "103.8 MB",
    "total": "512 MB"
  },
  "version": "1.0.0"
}
```

---

## 🛠️ 客户端集成示例

### JavaScript/TypeScript
```javascript
// 基础配置
const API_BASE_URL = 'http://211.159.179.141:3001/api';
let authToken = '';

// 设置认证Token
function setAuthToken(token) {
  authToken = token;
}

// 通用请求函数
async function apiRequest(endpoint, options = {}) {
  const url = `${API_BASE_URL}${endpoint}`;
  const headers = {
    'Content-Type': 'application/json',
    ...options.headers
  };
  
  if (authToken) {
    headers['Authorization'] = `Bearer ${authToken}`;
  }
  
  const response = await fetch(url, {
    ...options,
    headers
  });
  
  return response.json();
}

// 登录示例
async function login(username, password, captcha, captchaId) {
  const response = await apiRequest('/auth/login', {
    method: 'POST',
    body: JSON.stringify({
      username,
      password,
      captcha,
      captchaId
    })
  });
  
  if (response.success) {
    setAuthToken(response.data.token);
  }
  
  return response;
}

// 获取物品列表示例
async function getItems(page = 1, limit = 10) {
  return apiRequest(`/items?page=${page}&limit=${limit}`);
}
```

### Swift (iOS)
```swift
import Foundation

class APIClient {
    static let shared = APIClient()
    private let baseURL = "http://211.159.179.141:3001/api"
    private var authToken: String?
    
    func setAuthToken(_ token: String) {
        authToken = token
    }
    
    func request<T: Codable>(
        endpoint: String,
        method: HTTPMethod = .GET,
        body: Data? = nil,
        responseType: T.Type
    ) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            request.httpBody = body
        }
        
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
}
```

### Java (Android)
```java
public class APIClient {
    private static final String BASE_URL = "http://211.159.179.141:3001/api";
    private String authToken;
    private OkHttpClient client;
    
    public APIClient() {
        client = new OkHttpClient();
    }
    
    public void setAuthToken(String token) {
        this.authToken = token;
    }
    
    public void request(String endpoint, String method, String jsonBody, Callback callback) {
        Request.Builder requestBuilder = new Request.Builder()
            .url(BASE_URL + endpoint)
            .addHeader("Content-Type", "application/json");
            
        if (authToken != null) {
            requestBuilder.addHeader("Authorization", "Bearer " + authToken);
        }
        
        if (jsonBody != null) {
            RequestBody body = RequestBody.create(
                jsonBody, 
                MediaType.get("application/json")
            );
            requestBuilder.method(method, body);
        }
        
        Request request = requestBuilder.build();
        client.newCall(request).enqueue(callback);
    }
}
```

---

## ⚠️ 错误处理

### 标准错误响应格式
```json
{
  "success": false,
  "message": "错误描述",
  "error": {
    "code": "ERROR_CODE",
    "details": "详细错误信息"
  }
}
```

### 常见HTTP状态码
- `200`: 成功
- `201`: 创建成功
- `400`: 请求参数错误
- `401`: 未认证
- `403`: 权限不足
- `404`: 资源不存在
- `422`: 数据验证失败
- `500`: 服务器内部错误

---

## 🔒 安全注意事项

1. **Token安全**：
   - JWT Token应安全存储
   - 定期刷新Token
   - 登出时清除Token

2. **HTTPS使用**：
   - 生产环境必须使用HTTPS
   - 避免在不安全网络下传输敏感信息

3. **文件上传**：
   - 验证文件类型和大小
   - 使用安全的文件存储方式

4. **输入验证**：
   - 客户端和服务端都要进行输入验证
   - 防止XSS和SQL注入攻击

---

## 📞 技术支持

如有问题，请参考：
1. API响应中的错误信息
2. 服务器日志
3. 网络连接状态
4. 认证Token有效性

**联系方式**：
- 技术文档：查看项目README
- 问题反馈：提交Issue
- 紧急支持：联系开发团队