# 囤货助手 (Tun iOS)

一个智能的物品管理iOS应用，帮助用户管理家庭物品库存，避免过期浪费，优化购物决策。

## 功能特性

### 🏠 物品管理
- **智能分类**: 自动识别物品类别，支持自定义分类
- **批量操作**: 支持批量添加、编辑、删除物品
- **快速搜索**: 多维度搜索和筛选功能
- **库存追踪**: 实时库存数量管理
- **位置管理**: 记录物品存放位置

### 🤖 AI识别
- **图像识别**: 拍照自动识别物品信息
- **文字识别**: OCR识别包装上的文字信息
- **条码扫描**: 扫描条码获取商品详情
- **批量处理**: 一次性处理多张图片
- **智能建议**: AI推荐最佳存储方式和使用建议

### 📊 统计分析
- **消费分析**: 物品消费趋势和模式分析
- **过期预警**: 智能过期提醒和预测
- **库存报告**: 详细的库存状态报告
- **成本分析**: 购买成本和浪费成本统计
- **可视化图表**: 直观的数据展示

### 🔔 智能提醒
- **过期提醒**: 自定义过期提醒时间
- **库存预警**: 低库存自动提醒
- **购物建议**: 基于消费模式的购物建议
- **定期检查**: 定期库存检查提醒

### 👤 用户系统
- **账户管理**: 安全的用户注册和登录
- **数据同步**: 云端数据同步和备份
- **隐私保护**: 本地数据加密存储
- **多设备支持**: 跨设备数据同步

## 技术栈

### 前端框架
- **SwiftUI**: 现代化的用户界面框架
- **Combine**: 响应式编程框架
- **Core Data**: 本地数据持久化
- **CloudKit**: 云端数据同步

### AI和机器学习
- **Vision Framework**: 图像识别和文字识别
- **Core ML**: 本地机器学习模型
- **Create ML**: 自定义模型训练
- **Natural Language**: 文本处理和分析

### 网络和存储
- **URLSession**: 网络请求处理
- **Keychain**: 安全数据存储
- **UserDefaults**: 用户偏好设置
- **FileManager**: 文件系统管理

### 第三方依赖
- **Alamofire**: 网络请求库
- **SDWebImageSwiftUI**: 图片加载和缓存
- **Charts**: 数据可视化图表
- **CodeScanner**: 二维码/条码扫描
- **KeychainSwift**: 钥匙串访问
- **SwiftDate**: 日期处理
- **Lottie**: 动画效果

## 系统要求

- **iOS**: 15.0 或更高版本
- **Xcode**: 14.0 或更高版本
- **Swift**: 5.7 或更高版本
- **设备**: iPhone 8 或更新机型

## 安装指南

### 开发环境设置

1. **克隆项目**
   ```bash
   git clone https://github.com/your-username/tun-ios.git
   cd tun-ios
   ```

2. **安装依赖**
   ```bash
   # 使用 Swift Package Manager
   swift package resolve
   
   # 或者在 Xcode 中打开项目，自动解析依赖
   open tun-ios.xcodeproj
   ```

3. **配置开发者账号**
   - 在 Xcode 中设置你的开发者账号
   - 修改 Bundle Identifier
   - 配置签名证书

4. **运行项目**
   - 选择目标设备或模拟器
   - 按 Cmd+R 运行项目

### 生产环境部署

1. **配置生产环境**
   - 修改 `AppConfig.swift` 中的生产环境配置
   - 设置正确的 API 端点
   - 配置推送通知证书

2. **构建发布版本**
   ```bash
   # 使用 Xcode 构建
   xcodebuild -scheme tun-ios -configuration Release archive
   
   # 或者使用 fastlane（如果配置了）
   fastlane release
   ```

3. **App Store 提交**
   - 使用 Xcode Organizer 上传到 App Store Connect
   - 填写应用信息和截图
   - 提交审核

## 项目结构

```
tun-ios/
├── Models/                 # 数据模型
│   ├── User.swift
│   ├── Item.swift
│   ├── Category.swift
│   └── CoreDataStack.swift
├── Views/                  # 用户界面
│   ├── Auth/              # 认证相关视图
│   ├── Items/             # 物品管理视图
│   ├── AI/                # AI识别视图
│   ├── Statistics/        # 统计分析视图
│   ├── Settings/          # 设置视图
│   └── Components/        # 通用组件
├── ViewModels/            # 视图模型
│   ├── AuthViewModel.swift
│   ├── ItemViewModel.swift
│   └── AIViewModel.swift
├── Services/              # 业务服务
│   ├── AuthService.swift
│   ├── ItemService.swift
│   ├── AIService.swift
│   ├── NotificationManager.swift
│   ├── NetworkMonitor.swift
│   └── CacheManager.swift
├── Utils/                 # 工具类
│   ├── Constants.swift
│   ├── Extensions.swift
│   ├── Logger.swift
│   └── ErrorHandler.swift
├── Config/                # 配置文件
│   └── AppConfig.swift
├── Resources/             # 资源文件
│   ├── Assets.xcassets
│   ├── Localizable.strings
│   └── MLModels/
└── Tests/                 # 测试文件
    ├── UnitTests/
    ├── UITests/
    └── MockData/
```

## 开发指南

### 代码规范

1. **Swift 代码风格**
   - 遵循 Swift API Design Guidelines
   - 使用 SwiftLint 进行代码检查
   - 保持一致的命名规范

2. **架构模式**
   - 使用 MVVM 架构模式
   - 通过 Combine 实现数据绑定
   - 保持视图和业务逻辑分离

3. **错误处理**
   - 使用统一的错误处理机制
   - 提供用户友好的错误信息
   - 记录详细的错误日志

### 测试策略

1. **单元测试**
   - 测试业务逻辑和数据模型
   - 使用 Mock 对象隔离依赖
   - 保持高测试覆盖率

2. **UI 测试**
   - 测试关键用户流程
   - 使用 Page Object 模式
   - 自动化回归测试

3. **性能测试**
   - 监控内存使用情况
   - 测试网络请求性能
   - 优化启动时间

### 数据管理

1. **本地存储**
   - 使用 Core Data 管理复杂数据
   - 使用 UserDefaults 存储简单配置
   - 使用 Keychain 存储敏感信息

2. **云端同步**
   - 使用 CloudKit 同步用户数据
   - 处理同步冲突和错误
   - 支持离线模式

3. **缓存策略**
   - 图片缓存和预加载
   - API 响应缓存
   - 智能缓存清理

## API 文档

### 认证 API

```swift
// 用户注册
POST /api/auth/register
{
    "email": "user@example.com",
    "password": "password123",
    "name": "用户名"
}

// 用户登录
POST /api/auth/login
{
    "email": "user@example.com",
    "password": "password123"
}
```

### 物品管理 API

```swift
// 获取物品列表
GET /api/items?page=1&limit=20&category=食品

// 添加物品
POST /api/items
{
    "name": "苹果",
    "category": "水果",
    "quantity": 5,
    "expiryDate": "2024-01-15",
    "location": "冰箱"
}
```

### AI 识别 API

```swift
// 图片识别
POST /api/ai/recognize
Content-Type: multipart/form-data

// 批量识别
POST /api/ai/batch-recognize
Content-Type: multipart/form-data
```

## 贡献指南

### 如何贡献

1. **Fork 项目**
   - 点击 GitHub 页面的 Fork 按钮
   - 克隆你的 Fork 到本地

2. **创建分支**
   ```bash
   git checkout -b feature/new-feature
   ```

3. **提交更改**
   ```bash
   git add .
   git commit -m "Add new feature"
   git push origin feature/new-feature
   ```

4. **创建 Pull Request**
   - 在 GitHub 上创建 Pull Request
   - 详细描述你的更改
   - 等待代码审查

### 代码审查

- 所有代码必须通过审查才能合并
- 确保测试通过
- 遵循项目的代码规范
- 提供清晰的提交信息

## 许可证

本项目采用 MIT 许可证。详情请参阅 [LICENSE](LICENSE) 文件。

## 联系方式

- **项目主页**: https://github.com/your-username/tun-ios
- **问题反馈**: https://github.com/your-username/tun-ios/issues
- **邮箱**: support@tun-app.com
- **官网**: https://tun-app.com

## 更新日志

### v1.0.0 (2024-01-01)
- 🎉 首次发布
- ✨ 基础物品管理功能
- 🤖 AI 图像识别功能
- 📊 统计分析功能
- 🔔 智能提醒功能
- 👤 用户系统

### 即将推出
- 🛒 购物清单功能
- 🏪 商店价格比较
- 👥 家庭共享功能
- 🌐 多语言支持
- ⌚ Apple Watch 支持

---

感谢使用囤货助手！如果你觉得这个项目有用，请给我们一个 ⭐️