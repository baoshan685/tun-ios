#!/bin/bash

# 项目完整性测试脚本
echo "=== Tun iOS 项目完整性测试 ==="
echo

# 1. 检查项目结构
echo "1. 检查项目结构..."
required_files=(
    "tun-ios.xcodeproj/project.pbxproj"
    "tun-ios/tun_iosApp.swift"
    "tun-ios/ContentView.swift"
    "Info.plist"
    "tun-ios/Config/AppConfig.swift"
    "tun-ios/Services/NetworkService.swift"
    "tun-ios/Services/APIService.swift"
    "tun-iosTests/tun_iosTests.swift"
)

for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file - 缺失"
    fi
done
echo

# 2. 检查编译
echo "2. 检查编译..."
if xcodebuild -project tun-ios.xcodeproj -scheme tun-ios -configuration Debug -destination 'platform=iOS Simulator,name=iPhone 16' build > /tmp/build.log 2>&1; then
    echo "✅ 编译成功"
else
    echo "❌ 编译失败"
    echo "查看错误日志: tail -50 /tmp/build.log"
fi
echo

# 3. 检查测试
echo "3. 检查测试..."
if xcodebuild test -project tun-ios.xcodeproj -scheme tun-ios -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:tun-iosTests > /tmp/test.log 2>&1; then
    echo "✅ 测试通过"
else
    echo "❌ 测试失败"
    echo "查看错误日志: tail -50 /tmp/test.log"
fi
echo

# 4. 检查API配置
echo "4. 检查API配置..."
if grep -q "baseURL" tun-ios/Config/AppConfig.swift; then
    echo "✅ API配置存在"
else
    echo "❌ API配置缺失"
fi
echo

# 5. 检查权限配置
echo "5. 检查权限配置..."
required_permissions=(
    "NSCameraUsageDescription"
    "NSPhotoLibraryUsageDescription"
    "NSUserNotificationUsageDescription"
)

for permission in "${required_permissions[@]}"; do
    if grep -q "$permission" Info.plist; then
        echo "✅ $permission"
    else
        echo "❌ $permission - 缺失"
    fi
done
echo

echo "=== 测试完成 ==="
