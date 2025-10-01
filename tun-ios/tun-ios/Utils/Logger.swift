//
//  Logger.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import os.log

/// 日志管理器
class Logger {
    static let shared = Logger()
    
    private let osLog: OSLog
    private let dateFormatter: DateFormatter
    private let queue = DispatchQueue(label: "com.tun.logger", qos: .utility)
    private var logEntries: [LogEntry] = []
    private let maxLogEntries = 1000
    
    private init() {
        self.osLog = OSLog(subsystem: AppConfig.bundleIdentifier, category: "TunApp")
        self.dateFormatter = DateFormatter()
        self.dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        self.dateFormatter.locale = Locale(identifier: "en_US_POSIX")
    }
    
    // MARK: - 公共日志方法
    
    /// 调试日志
    func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(level: .debug, message: message, file: file, function: function, line: line)
    }
    
    /// 信息日志
    func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(level: .info, message: message, file: file, function: function, line: line)
    }
    
    /// 警告日志
    func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        log(level: .warning, message: message, file: file, function: function, line: line)
    }
    
    /// 错误日志
    func error(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        var fullMessage = message
        if let error = error {
            fullMessage += " Error: \(error.localizedDescription)"
        }
        log(level: .error, message: fullMessage, file: file, function: function, line: line)
    }
    
    /// 严重错误日志
    func critical(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
        var fullMessage = message
        if let error = error {
            fullMessage += " Error: \(error.localizedDescription)"
        }
        log(level: .critical, message: fullMessage, file: file, function: function, line: line)
    }
    
    // MARK: - 网络日志
    
    /// 网络请求日志
    func logNetworkRequest(_ request: URLRequest) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "🌐 Network Request: \(request.httpMethod ?? "GET") \(request.url?.absoluteString ?? "Unknown URL")"
        
        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            message += "\nHeaders: \(headers)"
        }
        
        if let body = request.httpBody,
           let bodyString = String(data: body, encoding: .utf8) {
            message += "\nBody: \(bodyString)"
        }
        
        debug(message)
    }
    
    /// 网络响应日志
    func logNetworkResponse(_ response: URLResponse?, data: Data?, error: Error?) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "🌐 Network Response:"
        
        if let httpResponse = response as? HTTPURLResponse {
            message += " Status: \(httpResponse.statusCode)"
            message += " URL: \(httpResponse.url?.absoluteString ?? "Unknown")"
        }
        
        if let data = data {
            message += " Data Size: \(data.count) bytes"
            
            if let responseString = String(data: data, encoding: .utf8) {
                let truncatedResponse = responseString.count > 1000 ? 
                    String(responseString.prefix(1000)) + "..." : responseString
                message += "\nResponse: \(truncatedResponse)"
            }
        }
        
        if let error = error {
            self.error(message, error: error)
        } else {
            debug(message)
        }
    }
    
    // MARK: - 用户行为日志
    
    /// 用户行为日志
    func logUserAction(_ action: String, parameters: [String: Any]? = nil) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "👤 User Action: \(action)"
        
        if let parameters = parameters, !parameters.isEmpty {
            message += " Parameters: \(parameters)"
        }
        
        info(message)
    }
    
    /// 页面访问日志
    func logPageView(_ pageName: String, parameters: [String: Any]? = nil) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "📱 Page View: \(pageName)"
        
        if let parameters = parameters, !parameters.isEmpty {
            message += " Parameters: \(parameters)"
        }
        
        info(message)
    }
    
    // MARK: - 性能日志
    
    /// 性能测量开始
    func startPerformanceMeasurement(_ identifier: String) -> PerformanceMeasurement {
        return PerformanceMeasurement(identifier: identifier, logger: self)
    }
    
    /// 记录性能指标
    func logPerformance(_ identifier: String, duration: TimeInterval, additionalInfo: [String: Any]? = nil) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "⏱️ Performance: \(identifier) took \(String(format: "%.3f", duration))s"
        
        if let additionalInfo = additionalInfo, !additionalInfo.isEmpty {
            message += " Info: \(additionalInfo)"
        }
        
        if duration > 1.0 {
            warning(message)
        } else {
            debug(message)
        }
    }
    
    // MARK: - 数据库日志
    
    /// 数据库操作日志
    func logDatabaseOperation(_ operation: String, table: String? = nil, duration: TimeInterval? = nil) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "💾 Database: \(operation)"
        
        if let table = table {
            message += " Table: \(table)"
        }
        
        if let duration = duration {
            message += " Duration: \(String(format: "%.3f", duration))s"
        }
        
        debug(message)
    }
    
    // MARK: - AI识别日志
    
    /// AI识别日志
    func logAIRecognition(_ type: String, success: Bool, duration: TimeInterval? = nil, confidence: Double? = nil) {
        guard AppConfig.Features.loggingEnabled else { return }
        
        var message = "🤖 AI Recognition: \(type) - \(success ? "Success" : "Failed")"
        
        if let duration = duration {
            message += " Duration: \(String(format: "%.3f", duration))s"
        }
        
        if let confidence = confidence {
            message += " Confidence: \(String(format: "%.2f", confidence))"
        }
        
        if success {
            info(message)
        } else {
            warning(message)
        }
    }
    
    // MARK: - 私有方法
    
    private func log(level: LogLevel, message: String, file: String, function: String, line: Int) {
        guard shouldLog(level: level) else { return }
        
        let fileName = URL(fileURLWithPath: file).lastPathComponent
        let timestamp = dateFormatter.string(from: Date())
        let logMessage = "[\(level.rawValue)] [\(timestamp)] [\(fileName):\(line)] \(function) - \(message)"
        
        // 输出到控制台
        if AppConfig.Development.isDebugMode {
            print(logMessage)
        }
        
        // 输出到系统日志
        os_log("%{public}@", log: osLog, type: level.osLogType, logMessage)
        
        // 保存到内存
        queue.async { [weak self] in
            self?.saveLogEntry(LogEntry(
                level: level,
                message: message,
                timestamp: Date(),
                file: fileName,
                function: function,
                line: line
            ))
        }
    }
    
    private func shouldLog(level: LogLevel) -> Bool {
        guard AppConfig.Features.loggingEnabled else { return false }
        return level.priority >= AppConfig.Development.logLevel.priority
    }
    
    private func saveLogEntry(_ entry: LogEntry) {
        logEntries.append(entry)
        
        // 限制日志条目数量
        if logEntries.count > maxLogEntries {
            logEntries.removeFirst(logEntries.count - maxLogEntries)
        }
    }
    
    // MARK: - 日志导出
    
    /// 获取所有日志条目
    func getAllLogEntries() -> [LogEntry] {
        return queue.sync {
            return logEntries
        }
    }
    
    /// 获取指定级别的日志条目
    func getLogEntries(level: LogLevel) -> [LogEntry] {
        return queue.sync {
            return logEntries.filter { $0.level == level }
        }
    }
    
    /// 获取指定时间范围的日志条目
    func getLogEntries(from startDate: Date, to endDate: Date) -> [LogEntry] {
        return queue.sync {
            return logEntries.filter { entry in
                return entry.timestamp >= startDate && entry.timestamp <= endDate
            }
        }
    }
    
    /// 导出日志为字符串
    func exportLogsAsString() -> String {
        let entries = getAllLogEntries()
        return entries.map { entry in
            let timestamp = dateFormatter.string(from: entry.timestamp)
            return "[\(entry.level.rawValue)] [\(timestamp)] [\(entry.file):\(entry.line)] \(entry.function) - \(entry.message)"
        }.joined(separator: "\n")
    }
    
    /// 清除所有日志
    func clearLogs() {
        queue.async { [weak self] in
            self?.logEntries.removeAll()
        }
    }
    
    /// 获取日志统计信息
    func getLogStatistics() -> LogStatistics {
        return queue.sync {
            let grouped = Dictionary(grouping: logEntries) { $0.level }
            return LogStatistics(
                totalEntries: logEntries.count,
                debugCount: grouped[.debug]?.count ?? 0,
                infoCount: grouped[.info]?.count ?? 0,
                warningCount: grouped[.warning]?.count ?? 0,
                errorCount: grouped[.error]?.count ?? 0,
                criticalCount: grouped[.critical]?.count ?? 0,
                oldestEntry: logEntries.first?.timestamp,
                newestEntry: logEntries.last?.timestamp
            )
        }
    }
}

// MARK: - LogLevel Extension
extension LogLevel {
    var osLogType: OSLogType {
        switch self {
        case .debug:
            return .debug
        case .info:
            return .info
        case .warning:
            return .default
        case .error:
            return .error
        case .critical:
            return .fault
        }
    }
    
    var emoji: String {
        switch self {
        case .debug:
            return "🐛"
        case .info:
            return "ℹ️"
        case .warning:
            return "⚠️"
        case .error:
            return "❌"
        case .critical:
            return "🚨"
        }
    }
}

// MARK: - 日志条目
struct LogEntry {
    let id = UUID()
    let level: LogLevel
    let message: String
    let timestamp: Date
    let file: String
    let function: String
    let line: Int
}

// MARK: - 日志统计
struct LogStatistics {
    let totalEntries: Int
    let debugCount: Int
    let infoCount: Int
    let warningCount: Int
    let errorCount: Int
    let criticalCount: Int
    let oldestEntry: Date?
    let newestEntry: Date?
    
    var errorRate: Double {
        guard totalEntries > 0 else { return 0 }
        return Double(errorCount + criticalCount) / Double(totalEntries)
    }
    
    var warningRate: Double {
        guard totalEntries > 0 else { return 0 }
        return Double(warningCount) / Double(totalEntries)
    }
}

// MARK: - 性能测量
class PerformanceMeasurement {
    private let identifier: String
    private let startTime: CFAbsoluteTime
    private let logger: Logger
    private var additionalInfo: [String: Any] = [:]
    
    init(identifier: String, logger: Logger) {
        self.identifier = identifier
        self.startTime = CFAbsoluteTimeGetCurrent()
        self.logger = logger
    }
    
    /// 添加额外信息
    func addInfo(_ key: String, value: Any) {
        additionalInfo[key] = value
    }
    
    /// 结束测量并记录日志
    func end() {
        let duration = CFAbsoluteTimeGetCurrent() - startTime
        logger.logPerformance(identifier, duration: duration, additionalInfo: additionalInfo.isEmpty ? nil : additionalInfo)
    }
}

// MARK: - 便捷日志函数
func logDebug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    Logger.shared.debug(message, file: file, function: function, line: line)
}

func logInfo(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    Logger.shared.info(message, file: file, function: function, line: line)
}

func logWarning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
    Logger.shared.warning(message, file: file, function: function, line: line)
}

func logError(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
    Logger.shared.error(message, error: error, file: file, function: function, line: line)
}

func logCritical(_ message: String, error: Error? = nil, file: String = #file, function: String = #function, line: Int = #line) {
    Logger.shared.critical(message, error: error, file: file, function: function, line: line)
}

func logUserAction(_ action: String, parameters: [String: Any]? = nil) {
    Logger.shared.logUserAction(action, parameters: parameters)
}

func logPageView(_ pageName: String, parameters: [String: Any]? = nil) {
    Logger.shared.logPageView(pageName, parameters: parameters)
}

func measurePerformance<T>(_ identifier: String, operation: () throws -> T) rethrows -> T {
    let measurement = Logger.shared.startPerformanceMeasurement(identifier)
    defer { measurement.end() }
    return try operation()
}

func measurePerformanceAsync<T>(_ identifier: String, operation: () async throws -> T) async rethrows -> T {
    let measurement = Logger.shared.startPerformanceMeasurement(identifier)
    defer { measurement.end() }
    return try await operation()
}