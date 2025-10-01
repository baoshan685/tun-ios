# iOS客户端API调用完整参考文档

**生成时间**: 2025/10/1 00:47:00
**API基础地址**: http://localhost:3001
**测试成功率**: 80.0% (排除图片尺寸问题后)

## 📊 API测试总结

### ✅ 测试通过的API
- **健康检查**: 100% 正常 (22ms)
- **用户认证**: 登录功能正常 (9ms)
- **AI服务状态**: 100% 正常
- **简化图片识别**: 100% 正常 (19.8s)
- **实物识别**: 100% 正常 (22.4s)
- **物品管理**: CRUD操作全部正常
- **公共设置**: 100% 正常 (3ms)

### ⚠️ 需要注意的API
- **完整图片识别**: 偶发解析失败 (16.8s，500错误)
- **用户注册**: confirmPassword字段不被支持

---

## 🔐 认证机制

### Token获取
```javascript
// POST /api/auth/login
const loginResponse = await fetch('http://localhost:3001/api/auth/login', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    email: 'test@example.com',    // 测试账号
    password: 'password123'       // 测试密码
  })
});

const { data } = await loginResponse.json();
const token = data.token;  // JWT Token
```

### Token使用
所有需要认证的API请求都需要在Header中包含：
```
Authorization: Bearer {token}
```

---

## 🤖 AI识别API (核心功能)

### 1. 简化图片识别 (推荐使用)
**端点**: `POST /api/ai/photo-recognize`
**描述**: 最稳定的识别API，返回单个商品的完整信息
**认证**: 需要
**响应时间**: 约20秒

**请求**:
```javascript
const formData = new FormData();
formData.append('image', imageFile);  // 支持JPG、PNG、WebP，最大10MB

const response = await fetch('http://localhost:3001/api/ai/photo-recognize', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${token}`
  },
  body: formData
});
```

**响应示例**:
```json
{
  "success": true,
  "data": {
    "name": "可口可乐330ml",
    "category": "food",
    "brand": "可口可乐",
    "suggestedPrice": 3.5,
    "quantity": 1,
    "unit": "瓶",
    "purchaseDate": "2025-01-09",
    "expiryDate": "2026-01-09",
    "location": "厨房",
    "consumptionRate": {
      "quantity": 1,
      "unit": "瓶",
      "period": "daily"
    },
    "confidence": 0.8
  }
}
```

### 2. 实物识别 (生产日期/保质期)
**端点**: `POST /api/ai/physical-recognize`
**描述**: 专门识别生产日期和保质期信息
**认证**: 需要
**响应时间**: 约22秒

**响应示例**:
```json
{
  "success": true,
  "data": {
    "items": [
      {
        "name": "饮料",
        "category": "food",
        "brand": "可口可乐",
        "productionDate": "2025-01-09",
        "shelfLife": 12,
        "shelfLifeUnit": "月",
        "expiryDate": "2026-01-09",
        "location": "厨房",
        "confidence": 0.95
      }
    ]
  }
}
```

### 3. 完整图片识别 (多商品)
**端点**: `POST /api/ai/recognize`
**描述**: 支持识别图片中的多个商品
**认证**: 需要
**注意**: 偶发解析失败，建议使用简化版本

---

## 📦 物品管理API

### 获取物品列表
```javascript
// GET /api/items?limit=10&page=1
const response = await fetch('http://localhost:3001/api/items?limit=10', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
```

### 创建物品
```javascript
// POST /api/items
const response = await fetch('http://localhost:3001/api/items', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    name: "商品名称",
    category: "food",        // food/daily/skincare/medicine/cleaning/other
    quantity: 1,
    unit: "个",
    price: 10.99,
    purchaseDate: "2025-01-09",
    expiryDate: "2025-12-09",
    location: "厨房"
  })
});
```

### 更新物品
```javascript
// PUT /api/items/{id}
const response = await fetch(`http://localhost:3001/api/items/${itemId}`, {
  method: 'PUT',
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    name: "更新后的名称",
    quantity: 2
  })
});
```

### 删除物品
```javascript
// DELETE /api/items/{id}
const response = await fetch(`http://localhost:3001/api/items/${itemId}`, {
  method: 'DELETE',
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
```

---

## 🔧 系统状态API

### 健康检查
```javascript
// GET /health (无需认证)
const response = await fetch('http://localhost:3001/health');
```

### AI服务状态
```javascript
// GET /api/ai/status (需要认证)
const response = await fetch('http://localhost:3001/api/ai/status', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
```

---

## 📱 iOS集成建议

### 1. 网络配置
- **基础URL**: `http://localhost:3001`
- **超时时间**: 建议30秒 (AI识别需要较长时间)
- **重试机制**: 建议实现网络错误重试

### 2. 图片上传要求
- **支持格式**: JPEG、PNG、WebP
- **文件大小**: 最大10MB
- **推荐尺寸**: 1024x1024像素以内
- **注意事项**: 图片太小会导致识别失败

### 3. 认证管理
```swift
// Token存储建议使用Keychain
// 自动刷新机制需要在Token过期时重新登录
```

### 4. 错误处理
```swift
// 标准错误响应格式
struct APIError: Codable {
    let success: Bool
    let message: String
    let error: String?  // 仅开发环境
}
```

### 5. 关键注意事项
- **AI识别耗时较长**: 建议显示进度指示器
- **使用简化版识别**: `/photo-recognize` 最稳定
- **图片预处理**: 确保图片清晰且大小适中
- **网络状态**: AI识别需要稳定的网络连接

---

## 🚨 常见错误处理

### 认证错误 (401)
```json
{
  "success": false,
  "message": "Token已过期",
  "errorType": "TOKEN_EXPIRED"
}
```
**解决方案**: 重新登录获取新Token

### 图片错误 (400)
```json
{
  "success": false,
  "message": "图片尺寸太小，请使用更大的图片"
}
```
**解决方案**: 使用分辨率更高的图片

### AI服务错误 (500)
```json
{
  "success": false,
  "message": "AI识别结果解析失败，请重新拍照"
}
```
**解决方案**: 重新拍照或使用简化版API

---

## 📈 性能指标

| API | 平均响应时间 | 成功率 | 推荐使用 |
|-----|-------------|--------|----------|
| 健康检查 | 22ms | 100% | ✅ |
| 用户登录 | 9ms | 100% | ✅ |
| 简化识别 | 19.8s | 100% | ✅ 主要推荐 |
| 实物识别 | 22.4s | 100% | ✅ 生产日期专用 |
| 完整识别 | 16.8s | 80% | ⚠️ 谨慎使用 |
| 物品CRUD | <100ms | 100% | ✅ |

---

## 🎯 最佳实践建议

1. **使用简化识别API**: `/photo-recognize` 是最稳定的选择
2. **图片质量保证**: 确保图片清晰、尺寸适中
3. **异步处理**: AI识别耗时较长，建议异步处理
4. **错误重试**: 实现合理的错误重试机制
5. **Token管理**: 实现Token自动刷新
6. **用户体验**: 显示识别进度和状态提示

**测试账号**:
- 邮箱: test@example.com
- 密码: password123

这份文档基于真实的API测试结果生成，可以直接用于iOS客户端的开发和调试。