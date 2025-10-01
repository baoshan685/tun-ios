import SwiftUI

/// 应用字体系统
struct AppFonts {
    // MARK: - 字体大小
    static let largeTitle: CGFloat = 34
    static let title1: CGFloat = 28
    static let title2: CGFloat = 22
    static let title3: CGFloat = 20
    static let headline: CGFloat = 17
    static let body: CGFloat = 17
    static let callout: CGFloat = 16
    static let subheadline: CGFloat = 15
    static let footnote: CGFloat = 13
    static let caption1: CGFloat = 12
    static let caption2: CGFloat = 11
    
    // MARK: - 字体权重
    enum Weight {
        case ultraLight
        case thin
        case light
        case regular
        case medium
        case semibold
        case bold
        case heavy
        case black
        
        var fontWeight: Font.Weight {
            switch self {
            case .ultraLight: return .ultraLight
            case .thin: return .thin
            case .light: return .light
            case .regular: return .regular
            case .medium: return .medium
            case .semibold: return .semibold
            case .bold: return .bold
            case .heavy: return .heavy
            case .black: return .black
            }
        }
    }
    
    // MARK: - 预定义字体样式
    static func largeTitle(_ weight: Weight = .regular) -> Font {
        return .system(size: largeTitle, weight: weight.fontWeight)
    }
    
    static func title1(_ weight: Weight = .regular) -> Font {
        return .system(size: title1, weight: weight.fontWeight)
    }
    
    static func title2(_ weight: Weight = .regular) -> Font {
        return .system(size: title2, weight: weight.fontWeight)
    }
    
    static func title3(_ weight: Weight = .regular) -> Font {
        return .system(size: title3, weight: weight.fontWeight)
    }
    
    static func headline(_ weight: Weight = .semibold) -> Font {
        return .system(size: headline, weight: weight.fontWeight)
    }
    
    static func body(_ weight: Weight = .regular) -> Font {
        return .system(size: body, weight: weight.fontWeight)
    }
    
    static func callout(_ weight: Weight = .regular) -> Font {
        return .system(size: callout, weight: weight.fontWeight)
    }
    
    static func subheadline(_ weight: Weight = .regular) -> Font {
        return .system(size: subheadline, weight: weight.fontWeight)
    }
    
    static func footnote(_ weight: Weight = .regular) -> Font {
        return .system(size: footnote, weight: weight.fontWeight)
    }
    
    static func caption1(_ weight: Weight = .regular) -> Font {
        return .system(size: caption1, weight: weight.fontWeight)
    }
    
    static func caption2(_ weight: Weight = .regular) -> Font {
        return .system(size: caption2, weight: weight.fontWeight)
    }
    
    // MARK: - 自定义字体
    static func custom(size: CGFloat, weight: Weight = .regular) -> Font {
        return .system(size: size, weight: weight.fontWeight)
    }
    
    // MARK: - 响应式字体
    static func responsive(base: CGFloat, scale: CGFloat = 1.0) -> Font {
        let screenWidth = UIScreen.main.bounds.width
        let scaleFactor = min(screenWidth / 375.0, 1.2) // 基于iPhone X尺寸
        let adjustedSize = base * scaleFactor * scale
        return .system(size: adjustedSize)
    }
    
    // MARK: - 特殊用途字体
    static let navigationTitle = title2(.semibold)
    static let buttonText = body(.medium)
    static let cardTitle = headline(.semibold)
    static let cardSubtitle = subheadline(.regular)
    static let tabBarItem = caption1(.medium)
    static let badge = caption2(.semibold)
    static let placeholder = body(.regular)
    static let errorText = footnote(.medium)
    static let successText = footnote(.medium)
    
    // MARK: - 数字字体（等宽）
    static func monospacedDigit(size: CGFloat, weight: Weight = .regular) -> Font {
        return .system(size: size, weight: weight.fontWeight, design: .monospaced)
    }
    
    static let priceText = monospacedDigit(size: title2, weight: .semibold)
    static let quantityText = monospacedDigit(size: body, weight: .medium)
    static let dateText = monospacedDigit(size: footnote, weight: .regular)
}

// MARK: - 字体修饰符
struct AppFontModifier: ViewModifier {
    let font: Font
    let color: Color
    let lineLimit: Int?
    let alignment: TextAlignment
    
    init(
        font: Font,
        color: Color = AppColors.textPrimary,
        lineLimit: Int? = nil,
        alignment: TextAlignment = .leading
    ) {
        self.font = font
        self.color = color
        self.lineLimit = lineLimit
        self.alignment = alignment
    }
    
    func body(content: Content) -> some View {
        content
            .font(font)
            .foregroundColor(color)
            .multilineTextAlignment(alignment)
            .lineLimit(lineLimit)
    }
}

// MARK: - Font扩展
extension Font {
    static func appFont(_ size: AppFontSize, weight: AppFonts.Weight = .regular) -> Font {
        switch size {
        case .largeTitle:
            return AppFonts.largeTitle(weight)
        case .title1:
            return AppFonts.title1(weight)
        case .title2:
            return AppFonts.title2(weight)
        case .title3:
            return AppFonts.title3(weight)
        case .headline:
            return AppFonts.headline(weight)
        case .body:
            return AppFonts.body(weight)
        case .callout:
            return AppFonts.callout(weight)
        case .subheadline:
            return AppFonts.subheadline(weight)
        case .footnote:
            return AppFonts.footnote(weight)
        case .caption1:
            return AppFonts.caption1(weight)
        case .caption2:
            return AppFonts.caption2(weight)
        }
    }
}

// MARK: - 字体大小枚举
enum AppFontSize {
    case largeTitle
    case title1
    case title2
    case title3
    case headline
    case body
    case callout
    case subheadline
    case footnote
    case caption1
    case caption2
}

// MARK: - View扩展
extension View {
    func appFont(
        _ font: Font,
        color: Color = AppColors.textPrimary,
        lineLimit: Int? = nil,
        alignment: TextAlignment = .leading
    ) -> some View {
        modifier(AppFontModifier(
            font: font,
            color: color,
            lineLimit: lineLimit,
            alignment: alignment
        ))
    }
}

// MARK: - 文本样式
struct TextStyle {
    let font: Font
    let color: Color
    let lineSpacing: CGFloat
    let letterSpacing: CGFloat
    
    init(
        font: Font,
        color: Color = AppColors.textPrimary,
        lineSpacing: CGFloat = 0,
        letterSpacing: CGFloat = 0
    ) {
        self.font = font
        self.color = color
        self.lineSpacing = lineSpacing
        self.letterSpacing = letterSpacing
    }
    
    // MARK: - 预定义文本样式
    static let heroTitle = TextStyle(
        font: AppFonts.largeTitle().weight(.bold),
        color: AppColors.textPrimary,
        lineSpacing: 2,
        letterSpacing: -0.5
    )
    
    static let sectionTitle = TextStyle(
        font: AppFonts.title3().weight(.semibold),
        color: AppColors.textPrimary,
        lineSpacing: 1
    )
    
    static let cardTitle = TextStyle(
        font: AppFonts.headline().weight(.semibold),
        color: AppColors.textPrimary
    )
    
    static let cardSubtitle = TextStyle(
        font: AppFonts.subheadline(),
        color: AppColors.textSecondary,
        lineSpacing: 1
    )
    
    static let bodyText = TextStyle(
        font: AppFonts.body(),
        color: AppColors.textPrimary,
        lineSpacing: 2
    )
    
    static let captionText = TextStyle(
        font: AppFonts.caption1(),
        color: AppColors.textTertiary
    )
    
    static let buttonLabel = TextStyle(
        font: AppFonts.buttonText,
        color: .white,
        letterSpacing: 0.5
    )
    
    static let errorMessage = TextStyle(
        font: AppFonts.footnote().weight(.medium),
        color: AppColors.error
    )
    
    static let successMessage = TextStyle(
        font: AppFonts.footnote().weight(.medium),
        color: AppColors.success
    )
}

// MARK: - 文本样式修饰符
struct TextStyleModifier: ViewModifier {
    let style: TextStyle
    
    func body(content: Content) -> some View {
        content
            .font(style.font)
            .foregroundColor(style.color)
            .lineSpacing(style.lineSpacing)
            .kerning(style.letterSpacing)
    }
}

extension View {
    func textStyle(_ style: TextStyle) -> some View {
        modifier(TextStyleModifier(style: style))
    }
}

#Preview {
    struct FontDemo: View {
        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("字体系统演示")
                        .textStyle(.heroTitle)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("标题字体")
                            .textStyle(.sectionTitle)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Large Title")
                                .font(AppFonts.largeTitle().weight(.bold))
                            Text("Title 1")
                                .font(AppFonts.title1().weight(.semibold))
                            Text("Title 2")
                                .font(AppFonts.title2().weight(.medium))
                            Text("Title 3")
                                .font(AppFonts.title3())
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("正文字体")
                            .textStyle(.sectionTitle)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Headline - 用于重要标题")
                                .font(AppFonts.headline())
                            Text("Body - 用于正文内容，这是一段较长的文本用来展示正文字体的效果")
                                .textStyle(.bodyText)
                            Text("Callout - 用于强调内容")
                                .font(AppFonts.callout())
                            Text("Subheadline - 用于副标题")
                                .textStyle(.cardSubtitle)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("辅助字体")
                            .textStyle(.sectionTitle)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Footnote - 用于脚注")
                                .font(AppFonts.footnote())
                            Text("Caption 1 - 用于图片说明")
                                .textStyle(.captionText)
                            Text("Caption 2 - 用于最小文本")
                                .font(AppFonts.caption2())
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("特殊字体")
                            .textStyle(.sectionTitle)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("价格: ¥123.45")
                                .font(AppFonts.priceText)
                                .foregroundColor(AppColors.primary)
                            
                            Text("数量: 42")
                                .font(AppFonts.quantityText)
                                .foregroundColor(AppColors.textSecondary)
                            
                            Text("日期: 2024-01-15")
                                .font(AppFonts.dateText)
                                .foregroundColor(AppColors.textTertiary)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Text("状态消息")
                            .textStyle(.sectionTitle)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("成功消息示例")
                                .textStyle(.successMessage)
                            
                            Text("错误消息示例")
                                .textStyle(.errorMessage)
                        }
                    }
                }
                .padding()
            }
        }
    }
    
    return FontDemo()
}