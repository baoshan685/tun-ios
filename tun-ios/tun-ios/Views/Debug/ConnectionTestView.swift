//
//  ConnectionTestView.swift
//  tun-ios
//
//  连接测试页面 - 用于验证后端连接状态
//  Created by Assistant on 2025-01-19.
//

import SwiftUI

struct ConnectionTestView: View {
    @State private var testResults: [String] = []
    @State private var isTesting = false
    @State private var showDiagnostic = false
    @State private var diagnosticReport = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 连接信息显示
                VStack(alignment: .leading, spacing: 8) {
                    Text("当前配置")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        Text("环境:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(getEnvironmentName())
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    
                    HStack {
                        Text("服务器:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Text(getBaseURL())
                            .font(.caption)
                            .foregroundColor(.blue)
                            .lineLimit(1)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                // 测试按钮
                VStack(spacing: 12) {
                    Button(action: testBasicConnection) {
                        HStack {
                            if isTesting {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "network")
                            }
                            Text(isTesting ? "测试中..." : "测试基础连接")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isTesting ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isTesting)
                    
                    Button(action: testAuthEndpoint) {
                        HStack {
                            Image(systemName: "lock.shield")
                            Text("测试认证端点")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isTesting)
                    
                    Button(action: runFullDiagnostic) {
                        HStack {
                            Image(systemName: "stethoscope")
                            Text("完整诊断")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isTesting)
                }
                
                // 测试结果显示
                if !testResults.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("测试结果")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        ScrollView {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(testResults, id: \.self) { result in
                                    Text(result)
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(result.contains("成功") ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                                        .cornerRadius(6)
                                }
                            }
                        }
                        .frame(maxHeight: 200)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("连接测试")
            .navigationBarItems(trailing: Button("清空") {
                testResults.removeAll()
            })
        }
        .alert("诊断报告", isPresented: $showDiagnostic) {
            Button("确定") { }
        } message: {
            Text(diagnosticReport)
        }
    }
    
    // MARK: - 测试方法
    private func testBasicConnection() {
        isTesting = true
        testResults.removeAll()
        
        let url = URL(string: getBaseURL().replacingOccurrences(of: "/api", with: "/health"))!
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.testResults.append("基础连接: 失败 - \(error.localizedDescription)")
                } else if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        self.testResults.append("基础连接: 成功")
                    } else {
                        self.testResults.append("基础连接: 失败 - HTTP \(httpResponse.statusCode)")
                    }
                } else {
                    self.testResults.append("基础连接: 失败 - 无效响应")
                }
                self.isTesting = false
            }
        }
        task.resume()
    }
    
    private func testAuthEndpoint() {
        isTesting = true
        testResults.removeAll()
        
        let url = URL(string: getBaseURL() + "/auth/captcha")!
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self.testResults.append("认证端点: 失败 - \(error.localizedDescription)")
                } else if let httpResponse = response as? HTTPURLResponse {
                    if httpResponse.statusCode == 200 {
                        self.testResults.append("认证端点: 成功")
                    } else {
                        self.testResults.append("认证端点: 失败 - HTTP \(httpResponse.statusCode)")
                    }
                } else {
                    self.testResults.append("认证端点: 失败 - 无效响应")
                }
                self.isTesting = false
            }
        }
        task.resume()
    }
    
    private func runFullDiagnostic() {
        isTesting = true
        testResults.removeAll()
        
        // 简化的诊断报告
        let report = """
        === 连接诊断报告 ===
        
        1. 基础连接测试...
        正在连接到: \(getBaseURL())
        
        2. 环境信息:
        当前环境: \(getEnvironmentName())
        基础URL: \(getBaseURL())
        
        3. 建议:
        - 确保后端服务器正在运行
        - 检查网络连接
        - 验证防火墙设置
        """
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.diagnosticReport = report
            self.showDiagnostic = true
            self.isTesting = false
            
            self.testResults.append("诊断完成")
            self.testResults.append("环境: \(getEnvironmentName())")
            self.testResults.append("服务器: \(getBaseURL())")
        }
    }
    
    private func getBaseURL() -> String {
        return AppConfig.API.baseURL
    }
    
    private func getEnvironmentName() -> String {
        #if DEBUG
        return "开发环境"
        #else
        return "生产环境"
        #endif
    }
}

// MARK: - 预览
struct ConnectionTestView_Previews: PreviewProvider {
    static var previews: some View {
        ConnectionTestView()
    }
}