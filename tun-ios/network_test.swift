import Foundation
import Network

// 测试网络连接到生产环境服务器
func testNetworkConnection() {
    let url = URL(string: "https://t.3i0.cn/api/")!
    
    let task = URLSession.shared.dataTask(with: url) { data, response, error in
        if let error = error {
            print("❌ 网络连接失败: \(error.localizedDescription)")
            return
        }
        
        if let httpResponse = response as? HTTPURLResponse {
            print("✅ 服务器响应状态码: \(httpResponse.statusCode)")
            print("📡 响应头: \(httpResponse.allHeaderFields)")
        }
        
        if let data = data, let responseString = String(data: data, encoding: .utf8) {
            print("📄 响应内容: \(responseString)")
        }
    }
    
    task.resume()
}

// 测试API端点
func testAPIEndpoints() {
    let endpoints = [
        "https://t.3i0.cn/api/",
        "https://t.3i0.cn/api/auth/login",
        "https://t.3i0.cn/api/items"
    ]
    
    for endpoint in endpoints {
        guard let url = URL(string: endpoint) else { continue }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            print("\n🔍 测试端点: \(endpoint)")
            
            if let error = error {
                print("❌ 错误: \(error.localizedDescription)")
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                print("📊 状态码: \(httpResponse.statusCode)")
                
                if let data = data, let responseString = String(data: data, encoding: .utf8) {
                    print("📝 响应: \(responseString.prefix(200))")
                }
            }
        }
        
        task.resume()
    }
}

// 运行测试
print("🚀 开始网络连接测试...")
testNetworkConnection()
testAPIEndpoints()

// 保持程序运行以等待异步响应
RunLoop.main.run(until: Date(timeIntervalSinceNow: 10))
print("✅ 网络测试完成")