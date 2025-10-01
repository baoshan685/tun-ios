// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "tun-ios",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "tun-ios",
            targets: ["tun-ios"]
        ),
    ],
    dependencies: [
        // Networking
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0"),
        
        // Image Loading and Caching
        .package(url: "https://github.com/SDWebImage/SDWebImageSwiftUI.git", from: "2.2.0"),
        
        // Charts for Statistics
        .package(url: "https://github.com/danielgindi/Charts.git", from: "4.1.0"),
        
        // Keychain Access
        .package(url: "https://github.com/evgenyneu/keychain-swift.git", from: "20.0.0"),
        
        // Camera and Photo Picker
        .package(url: "https://github.com/exyte/ActivityIndicatorView.git", from: "1.1.0"),
        
        // QR Code Scanner
        .package(url: "https://github.com/twostraws/CodeScanner.git", from: "2.3.0"),
        
        // JSON Parsing
        .package(url: "https://github.com/Flight-School/AnyCodable.git", from: "0.6.0"),
        
        // Date Formatting
        .package(url: "https://github.com/malcommac/SwiftDate.git", from: "7.0.0"),
        
        // File Management
        .package(url: "https://github.com/JohnSundell/Files.git", from: "4.2.0"),
    ],
    targets: [
        .target(
            name: "tun-ios",
            dependencies: [
                .product(name: "Alamofire", package: "Alamofire"),
                .product(name: "SDWebImageSwiftUI", package: "SDWebImageSwiftUI"),
                .product(name: "DGCharts", package: "Charts"),
                .product(name: "KeychainSwift", package: "keychain-swift"),
                .product(name: "ActivityIndicatorView", package: "ActivityIndicatorView"),
                .product(name: "CodeScanner", package: "CodeScanner"),
                .product(name: "AnyCodable", package: "AnyCodable"),
                .product(name: "SwiftDate", package: "SwiftDate"),
                .product(name: "Files", package: "Files"),
            ],
            path: "tun-ios"
        ),
        .testTarget(
            name: "tun-iosTests",
            dependencies: ["tun-ios"],
            path: "tun-iosTests"
        ),
    ]
)