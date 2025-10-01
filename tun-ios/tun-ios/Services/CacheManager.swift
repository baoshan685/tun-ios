//
//  CacheManager.swift
//  tun-ios
//
//  Created by Apple on 2025/9/8.
//

import Foundation
import UIKit
import Combine
import SwiftUI

/// 缓存管理器
class CacheManager: ObservableObject {
    static let shared = CacheManager()
    
    @Published var cacheSize: Int64 = 0
    @Published var isClearing = false
    
    private let fileManager = FileManager.default
    private let logger = Logger.shared
    private let queue = DispatchQueue(label: "CacheManager", qos: .utility)
    
    // 缓存目录
    private lazy var cacheDirectory: URL = {
        return fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first!
    }()
    
    private lazy var imageCache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = AppConfig.Cache.maxImageCacheCount
        cache.totalCostLimit = AppConfig.Cache.maxImageCacheSize
        return cache
    }()
    
    private lazy var dataCache: NSCache<NSString, NSData> = {
        let cache = NSCache<NSString, NSData>()
        cache.countLimit = AppConfig.Cache.maxDataCacheCount
        cache.totalCostLimit = AppConfig.Cache.maxDataCacheSize
        return cache
    }()
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        setupMemoryWarningObserver()
        calculateCacheSize()
    }
    
    // MARK: - 图片缓存
    
    /// 缓存图片
    func cacheImage(_ image: UIImage, forKey key: String) {
        let nsKey = NSString(string: key)
        let cost = Int(image.size.width * image.size.height * 4) // 估算内存占用
        
        imageCache.setObject(image, forKey: nsKey, cost: cost)
        
        // 异步保存到磁盘
        queue.async { [weak self] in
            self?.saveImageToDisk(image, key: key)
        }
        
        logger.debug("Cached image for key: \(key)")
    }
    
    /// 获取缓存的图片
    func getCachedImage(forKey key: String) -> UIImage? {
        let nsKey = NSString(string: key)
        
        // 先从内存缓存获取
        if let image = imageCache.object(forKey: nsKey) {
            logger.debug("Retrieved image from memory cache: \(key)")
            return image
        }
        
        // 从磁盘缓存获取
        if let image = loadImageFromDisk(key: key) {
            // 重新加入内存缓存
            let cost = Int(image.size.width * image.size.height * 4)
            imageCache.setObject(image, forKey: nsKey, cost: cost)
            logger.debug("Retrieved image from disk cache: \(key)")
            return image
        }
        
        return nil
    }
    
    /// 移除图片缓存
    func removeImageCache(forKey key: String) {
        let nsKey = NSString(string: key)
        imageCache.removeObject(forKey: nsKey)
        
        queue.async { [weak self] in
            self?.removeImageFromDisk(key: key)
        }
        
        logger.debug("Removed image cache for key: \(key)")
    }
    
    // MARK: - 数据缓存
    
    /// 缓存数据
    func cacheData<T: Codable>(_ data: T, forKey key: String, expiration: TimeInterval? = nil) {
        do {
            let jsonData = try JSONEncoder().encode(data)
            let nsKey = NSString(string: key)
            let nsData = NSData(data: jsonData)
            
            dataCache.setObject(nsData, forKey: nsKey, cost: jsonData.count)
            
            // 异步保存到磁盘
            queue.async { [weak self] in
                self?.saveDataToDisk(jsonData, key: key, expiration: expiration)
            }
            
            logger.debug("Cached data for key: \(key)")
        } catch {
            logger.error("Failed to cache data for key: \(key)", error: error)
        }
    }
    
    /// 获取缓存的数据
    func getCachedData<T: Codable>(forKey key: String, type: T.Type) -> T? {
        let nsKey = NSString(string: key)
        
        // 先从内存缓存获取
        if let nsData = dataCache.object(forKey: nsKey) {
            do {
                let data = Data(nsData)
                let object = try JSONDecoder().decode(type, from: data)
                logger.debug("Retrieved data from memory cache: \(key)")
                return object
            } catch {
                logger.error("Failed to decode cached data: \(key)", error: error)
                dataCache.removeObject(forKey: nsKey)
            }
        }
        
        // 从磁盘缓存获取
        if let data = loadDataFromDisk(key: key) {
            do {
                let object = try JSONDecoder().decode(type, from: data)
                // 重新加入内存缓存
                let nsData = NSData(data: data)
                dataCache.setObject(nsData, forKey: nsKey, cost: data.count)
                logger.debug("Retrieved data from disk cache: \(key)")
                return object
            } catch {
                logger.error("Failed to decode disk cached data: \(key)", error: error)
                removeDataFromDisk(key: key)
            }
        }
        
        return nil
    }
    
    /// 移除数据缓存
    func removeDataCache(forKey key: String) {
        let nsKey = NSString(string: key)
        dataCache.removeObject(forKey: nsKey)
        
        queue.async { [weak self] in
            self?.removeDataFromDisk(key: key)
        }
        
        logger.debug("Removed data cache for key: \(key)")
    }
    
    // MARK: - 磁盘操作
    
    private func saveImageToDisk(_ image: UIImage, key: String) {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return }
        
        let url = imageCacheURL(for: key)
        
        do {
            try data.write(to: url)
        } catch {
            logger.error("Failed to save image to disk: \(key)", error: error)
        }
    }
    
    private func loadImageFromDisk(key: String) -> UIImage? {
        let url = imageCacheURL(for: key)
        
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        
        do {
            let data = try Data(contentsOf: url)
            return UIImage(data: data)
        } catch {
            logger.error("Failed to load image from disk: \(key)", error: error)
            return nil
        }
    }
    
    private func removeImageFromDisk(key: String) {
        let url = imageCacheURL(for: key)
        
        do {
            try fileManager.removeItem(at: url)
        } catch {
            logger.error("Failed to remove image from disk: \(key)", error: error)
        }
    }
    
    private func saveDataToDisk(_ data: Data, key: String, expiration: TimeInterval?) {
        let cacheItem = CacheItem(data: data, expiration: expiration.map { Date().addingTimeInterval($0) })
        
        do {
            let itemData = try JSONEncoder().encode(cacheItem)
            let url = dataCacheURL(for: key)
            try itemData.write(to: url)
        } catch {
            logger.error("Failed to save data to disk: \(key)", error: error)
        }
    }
    
    private func loadDataFromDisk(key: String) -> Data? {
        let url = dataCacheURL(for: key)
        
        guard fileManager.fileExists(atPath: url.path) else { return nil }
        
        do {
            let itemData = try Data(contentsOf: url)
            let cacheItem = try JSONDecoder().decode(CacheItem.self, from: itemData)
            
            // 检查是否过期
            if let expiration = cacheItem.expiration, expiration < Date() {
                removeDataFromDisk(key: key)
                return nil
            }
            
            return cacheItem.data
        } catch {
            logger.error("Failed to load data from disk: \(key)", error: error)
            removeDataFromDisk(key: key)
            return nil
        }
    }
    
    private func removeDataFromDisk(key: String) {
        let url = dataCacheURL(for: key)
        
        do {
            try fileManager.removeItem(at: url)
        } catch {
            logger.error("Failed to remove data from disk: \(key)", error: error)
        }
    }
    
    // MARK: - URL生成
    
    private func imageCacheURL(for key: String) -> URL {
        let fileName = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? key
        return cacheDirectory.appendingPathComponent("images").appendingPathComponent("\(fileName).jpg")
    }
    
    private func dataCacheURL(for key: String) -> URL {
        let fileName = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? key
        return cacheDirectory.appendingPathComponent("data").appendingPathComponent("\(fileName).cache")
    }
    
    // MARK: - 缓存清理
    
    /// 清除所有缓存
    func clearAll() {
        isClearing = true
        
        queue.async { [weak self] in
            self?.clearMemoryCache()
            self?.clearDiskCache()
            
            DispatchQueue.main.async {
                self?.isClearing = false
                self?.calculateCacheSize()
                self?.logger.info("All cache cleared")
            }
        }
    }
    
    /// 清除内存缓存
    func clearMemoryCache() {
        imageCache.removeAllObjects()
        dataCache.removeAllObjects()
        logger.info("Memory cache cleared")
    }
    
    /// 清除磁盘缓存
    func clearDiskCache() {
        let imageCacheDir = cacheDirectory.appendingPathComponent("images")
        let dataCacheDir = cacheDirectory.appendingPathComponent("data")
        
        do {
            if fileManager.fileExists(atPath: imageCacheDir.path) {
                try fileManager.removeItem(at: imageCacheDir)
            }
            
            if fileManager.fileExists(atPath: dataCacheDir.path) {
                try fileManager.removeItem(at: dataCacheDir)
            }
            
            // 重新创建目录
            try fileManager.createDirectory(at: imageCacheDir, withIntermediateDirectories: true)
            try fileManager.createDirectory(at: dataCacheDir, withIntermediateDirectories: true)
            
            logger.info("Disk cache cleared")
        } catch {
            logger.error("Failed to clear disk cache", error: error)
        }
    }
    
    /// 清除过期缓存
    func clearExpiredCache() {
        queue.async { [weak self] in
            self?.clearExpiredDataCache()
            
            DispatchQueue.main.async {
                self?.calculateCacheSize()
                self?.logger.info("Expired cache cleared")
            }
        }
    }
    
    private func clearExpiredDataCache() {
        let dataCacheDir = cacheDirectory.appendingPathComponent("data")
        
        guard fileManager.fileExists(atPath: dataCacheDir.path) else { return }
        
        do {
            let files = try fileManager.contentsOfDirectory(at: dataCacheDir, includingPropertiesForKeys: nil)
            
            for file in files {
                do {
                    let data = try Data(contentsOf: file)
                    let cacheItem = try JSONDecoder().decode(CacheItem.self, from: data)
                    
                    if let expiration = cacheItem.expiration, expiration < Date() {
                        try fileManager.removeItem(at: file)
                        logger.debug("Removed expired cache file: \(file.lastPathComponent)")
                    }
                } catch {
                    // 如果无法解析，删除文件
                    try? fileManager.removeItem(at: file)
                }
            }
        } catch {
            logger.error("Failed to clear expired cache", error: error)
        }
    }
    
    // MARK: - 缓存大小计算
    
    /// 计算缓存大小
    func calculateCacheSize() {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            let size = self.calculateDirectorySize(self.cacheDirectory)
            
            DispatchQueue.main.async {
                self.cacheSize = size
            }
        }
    }
    
    private func calculateDirectorySize(_ directory: URL) -> Int64 {
        var size: Int64 = 0
        
        guard fileManager.fileExists(atPath: directory.path) else { return 0 }
        
        do {
            let files = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.fileSizeKey], options: .skipsHiddenFiles)
            
            for file in files {
                do {
                    let attributes = try fileManager.attributesOfItem(atPath: file.path)
                    if let fileSize = attributes[.size] as? Int64 {
                        size += fileSize
                    }
                } catch {
                    logger.error("Failed to get file size: \(file.path)", error: error)
                }
            }
        } catch {
            logger.error("Failed to calculate directory size: \(directory.path)", error: error)
        }
        
        return size
    }
    
    /// 格式化缓存大小
    func formattedCacheSize() -> String {
        return ByteCountFormatter.string(fromByteCount: cacheSize, countStyle: .file)
    }
    
    // MARK: - 内存警告处理
    
    private func setupMemoryWarningObserver() {
        NotificationCenter.default.publisher(for: UIApplication.didReceiveMemoryWarningNotification)
            .sink { [weak self] _ in
                self?.handleMemoryWarning()
            }
            .store(in: &cancellables)
    }
    
    private func handleMemoryWarning() {
        logger.warning("Memory warning received, clearing memory cache")
        clearMemoryCache()
    }
    
    // MARK: - 缓存统计
    
    /// 获取缓存统计信息
    func getCacheStatistics() -> CacheStatistics {
        let imageCacheCount = imageCache.countLimit > 0 ? imageCache.countLimit : 0
        let dataCacheCount = dataCache.countLimit > 0 ? dataCache.countLimit : 0
        
        return CacheStatistics(
            totalSize: cacheSize,
            imageCacheCount: imageCacheCount,
            dataCacheCount: dataCacheCount,
            memoryUsage: getMemoryUsage(),
            diskUsage: cacheSize
        )
    }
    
    private func getMemoryUsage() -> Int64 {
        // 估算内存使用量
        return Int64(imageCache.totalCostLimit + dataCache.totalCostLimit)
    }
}

// MARK: - 缓存项
struct CacheItem: Codable {
    let data: Data
    let expiration: Date?
}

// MARK: - 缓存统计
struct CacheStatistics {
    let totalSize: Int64
    let imageCacheCount: Int
    let dataCacheCount: Int
    let memoryUsage: Int64
    let diskUsage: Int64
    
    var formattedTotalSize: String {
        return ByteCountFormatter.string(fromByteCount: totalSize, countStyle: .file)
    }
    
    var formattedMemoryUsage: String {
        return ByteCountFormatter.string(fromByteCount: memoryUsage, countStyle: .memory)
    }
    
    var formattedDiskUsage: String {
        return ByteCountFormatter.string(fromByteCount: diskUsage, countStyle: .file)
    }
}

// MARK: - SwiftUI集成
struct CacheManagementView: View {
    @StateObject private var cacheManager = CacheManager.shared
    @State private var showingClearAlert = false
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("缓存大小")
                Spacer()
                Text(cacheManager.formattedCacheSize())
                    .foregroundColor(.secondary)
            }
            
            Button("清除缓存") {
                showingClearAlert = true
            }
            .disabled(cacheManager.isClearing || cacheManager.cacheSize == 0)
            
            if cacheManager.isClearing {
                ProgressView("正在清除缓存...")
            }
        }
        .alert("清除缓存", isPresented: $showingClearAlert) {
            Button("取消", role: .cancel) { }
            Button("确定", role: .destructive) {
                cacheManager.clearAll()
            }
        } message: {
            Text("确定要清除所有缓存吗？这将删除 \(cacheManager.formattedCacheSize()) 的数据。")
        }
        .onAppear {
            cacheManager.calculateCacheSize()
        }
    }
}

// MARK: - 便捷访问
extension CacheManager {
    /// 缓存网络图片
    func cacheNetworkImage(from url: URL, completion: @escaping (UIImage?) -> Void) {
        let key = url.absoluteString
        
        // 先检查缓存
        if let cachedImage = getCachedImage(forKey: key) {
            completion(cachedImage)
            return
        }
        
        // 下载图片
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, let image = UIImage(data: data) else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            // 缓存图片
            self?.cacheImage(image, forKey: key)
            
            DispatchQueue.main.async {
                completion(image)
            }
        }.resume()
    }
}