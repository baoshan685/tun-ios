import SwiftUI

/// 应用颜色系统
struct AppColors {
    // MARK: - 主色调
    static let primary = Color(red: 0.2, green: 0.6, blue: 1.0)        // #3399FF
    static let primaryLight = Color(red: 0.4, green: 0.7, blue: 1.0)   // #66B3FF
    static let primaryDark = Color(red: 0.1, green: 0.4, blue: 0.8)    // #1A66CC
    
    // MARK: - 辅助色调
    static let secondary = Color(red: 0.5, green: 0.2, blue: 0.8)      // #8033CC
    static let secondaryLight = Color(red: 0.7, green: 0.4, blue: 0.9) // #B366E6
    static let secondaryDark = Color(red: 0.3, green: 0.1, blue: 0.6)  // #4D1A99
    
    // MARK: - 强调色
    static let accent = Color(red: 1.0, green: 0.6, blue: 0.0)         // #FF9900
    static let accentLight = Color(red: 1.0, green: 0.8, blue: 0.4)    // #FFCC66
    static let accentDark = Color(red: 0.8, green: 0.4, blue: 0.0)     // #CC6600
    
    // MARK: - 状态色
    static let success = Color(red: 0.2, green: 0.8, blue: 0.4)        // #33CC66
    static let warning = Color(red: 1.0, green: 0.8, blue: 0.0)        // #FFCC00
    static let error = Color(red: 1.0, green: 0.3, blue: 0.3)          // #FF4D4D
    static let info = Color(red: 0.2, green: 0.7, blue: 1.0)           // #33B3FF
    
    // MARK: - 中性色
    static let textPrimary = Color(red: 0.1, green: 0.1, blue: 0.1)    // #1A1A1A
    static let textSecondary = Color(red: 0.4, green: 0.4, blue: 0.4)  // #666666
    static let textTertiary = Color(red: 0.6, green: 0.6, blue: 0.6)   // #999999
    static let textDisabled = Color(red: 0.8, green: 0.8, blue: 0.8)   // #CCCCCC
    
    // MARK: - 背景色
    static let background = Color(red: 0.98, green: 0.98, blue: 0.98)  // #FAFAFA
    static let surface = Color.white                                    // #FFFFFF
    static let surfaceSecondary = Color(red: 0.96, green: 0.96, blue: 0.96) // #F5F5F5
    static let surfaceTertiary = Color(red: 0.94, green: 0.94, blue: 0.94)  // #F0F0F0
    static let cardBackground = Color.white                             // #FFFFFF
    
    // MARK: - 边框色
    static let border = Color(red: 0.9, green: 0.9, blue: 0.9)         // #E6E6E6
    static let borderLight = Color(red: 0.95, green: 0.95, blue: 0.95) // #F2F2F2
    static let borderDark = Color(red: 0.8, green: 0.8, blue: 0.8)     // #CCCCCC
    
    // MARK: - 阴影色
    static let shadow = Color.black.opacity(0.1)
    static let shadowLight = Color.black.opacity(0.05)
    static let shadowDark = Color.black.opacity(0.2)
    
    // MARK: - 毛玻璃效果色
    static let glassBackground = Color.white.opacity(0.8)
    static let glassBorder = Color.white.opacity(0.2)
    
    // MARK: - 渐变色
    static let primaryGradient = LinearGradient(
        colors: [primary, primaryLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let secondaryGradient = LinearGradient(
        colors: [secondary, secondaryLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let accentGradient = LinearGradient(
        colors: [accent, accentLight],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let surfaceGradient = LinearGradient(
        colors: [surface, surfaceSecondary],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let gradientPrimary = LinearGradient(
        colors: [primary, primaryDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - 颜色扩展
extension Color {
    // MARK: - 应用颜色快捷访问
    static var appPrimary: Color { AppColors.primary }
    static var appPrimaryLight: Color { AppColors.primaryLight }
    static var appPrimaryDark: Color { AppColors.primaryDark }
    
    static var appSecondary: Color { AppColors.secondary }
    static var appSecondaryLight: Color { AppColors.secondaryLight }
    static var appSecondaryDark: Color { AppColors.secondaryDark }
    
    static var appAccent: Color { AppColors.accent }
    static var appAccentLight: Color { AppColors.accentLight }
    static var appAccentDark: Color { AppColors.accentDark }
    
    static var appSuccess: Color { AppColors.success }
    static var appWarning: Color { AppColors.warning }
    static var appError: Color { AppColors.error }
    static var appInfo: Color { AppColors.info }
    
    static var appTextPrimary: Color { AppColors.textPrimary }
    static var appTextSecondary: Color { AppColors.textSecondary }
    static var appTextTertiary: Color { AppColors.textTertiary }
    static var appTextDisabled: Color { AppColors.textDisabled }
    
    static var appBackground: Color { AppColors.background }
    static var appSurface: Color { AppColors.surface }
    static var appSurfaceSecondary: Color { AppColors.surfaceSecondary }
    static var appSurfaceTertiary: Color { AppColors.surfaceTertiary }
    static var appCardBackground: Color { AppColors.cardBackground }
    
    static var appBorder: Color { AppColors.border }
    static var appBorderLight: Color { AppColors.borderLight }
    static var appBorderDark: Color { AppColors.borderDark }
    
    static var appShadow: Color { AppColors.shadow }
    static var appShadowLight: Color { AppColors.shadowLight }
    static var appShadowDark: Color { AppColors.shadowDark }
    
    static var appGlassBackground: Color { AppColors.glassBackground }
    static var appGlassBorder: Color { AppColors.glassBorder }
    
    // 中性色系列
    static var appNeutral50: Color { Color(red: 0.98, green: 0.98, blue: 0.98) }
    static var appNeutral100: Color { Color(red: 0.96, green: 0.96, blue: 0.96) }
    static var appNeutral200: Color { Color(red: 0.9, green: 0.9, blue: 0.9) }
    static var appNeutral300: Color { Color(red: 0.8, green: 0.8, blue: 0.8) }
    static var appNeutral400: Color { Color(red: 0.6, green: 0.6, blue: 0.6) }
    static var appNeutral500: Color { Color(red: 0.4, green: 0.4, blue: 0.4) }
    static var appNeutral600: Color { Color(red: 0.3, green: 0.3, blue: 0.3) }
    static var appNeutral700: Color { Color(red: 0.2, green: 0.2, blue: 0.2) }
    static var appNeutral800: Color { Color(red: 0.1, green: 0.1, blue: 0.1) }
    static var appNeutral900: Color { Color(red: 0.05, green: 0.05, blue: 0.05) }
    
    /// 从十六进制字符串创建颜色
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// 调整颜色亮度
    func brightness(_ amount: Double) -> Color {
        return Color(UIColor(self).withBrightness(amount))
    }
    
    /// 调整颜色饱和度
    func saturation(_ amount: Double) -> Color {
        return Color(UIColor(self).withSaturation(amount))
    }
}

// MARK: - UIColor扩展
extension UIColor {
    func withBrightness(_ brightness: Double) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var currentBrightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        if getHue(&hue, saturation: &saturation, brightness: &currentBrightness, alpha: &alpha) {
            return UIColor(hue: hue, saturation: saturation, brightness: CGFloat(brightness), alpha: alpha)
        }
        return self
    }
    
    func withSaturation(_ saturation: Double) -> UIColor {
        var hue: CGFloat = 0
        var currentSaturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        if getHue(&hue, saturation: &currentSaturation, brightness: &brightness, alpha: &alpha) {
            return UIColor(hue: hue, saturation: CGFloat(saturation), brightness: brightness, alpha: alpha)
        }
        return self
    }
}

#Preview {
    struct ColorPalette: View {
        var body: some View {
            ScrollView {
                VStack(spacing: 20) {
                    Text("应用颜色系统")
                        .font(.title)
                        .foregroundColor(AppColors.textPrimary)
                    
                    // 主色调
                    ColorSection(title: "主色调", colors: [
                        ("Primary", AppColors.primary),
                        ("Primary Light", AppColors.primaryLight),
                        ("Primary Dark", AppColors.primaryDark)
                    ])
                    
                    // 辅助色调
                    ColorSection(title: "辅助色调", colors: [
                        ("Secondary", AppColors.secondary),
                        ("Secondary Light", AppColors.secondaryLight),
                        ("Secondary Dark", AppColors.secondaryDark)
                    ])
                    
                    // 强调色
                    ColorSection(title: "强调色", colors: [
                        ("Accent", AppColors.accent),
                        ("Accent Light", AppColors.accentLight),
                        ("Accent Dark", AppColors.accentDark)
                    ])
                    
                    // 状态色
                    ColorSection(title: "状态色", colors: [
                        ("Success", AppColors.success),
                        ("Warning", AppColors.warning),
                        ("Error", AppColors.error),
                        ("Info", AppColors.info)
                    ])
                }
                .padding()
            }
        }
    }
    
    struct ColorSection: View {
        let title: String
        let colors: [(String, Color)]
        
        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
                    ForEach(colors, id: \.0) { name, color in
                        VStack {
                            Rectangle()
                                .fill(color)
                                .frame(height: 60)
                                .cornerRadius(8)
                            
                            Text(name)
                                .font(.caption)
                                .foregroundColor(AppColors.textSecondary)
                        }
                    }
                }
            }
        }
    }
    
    return ColorPalette()
}