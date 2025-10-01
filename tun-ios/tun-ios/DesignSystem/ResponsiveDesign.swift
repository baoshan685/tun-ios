import SwiftUI

/// 设备类型枚举
enum DeviceType {
    case iPhone
    case iPadPortrait
    case iPadLandscape
    case mac
    
    static var current: DeviceType {
        #if os(macOS)
        return .mac
        #else
        let idiom = UIDevice.current.userInterfaceIdiom
        switch idiom {
        case .phone:
            return .iPhone
        case .pad:
            let orientation = UIDevice.current.orientation
            return orientation.isLandscape ? .iPadLandscape : .iPadPortrait
        default:
            return .iPhone
        }
        #endif
    }
}

/// 屏幕尺寸类别
enum ScreenSize {
    case compact    // iPhone SE, iPhone 12 mini
    case regular    // iPhone 12, iPhone 13
    case large      // iPhone 12 Pro Max, iPhone 13 Pro Max
    case extraLarge // iPad
    
    static var current: ScreenSize {
        let width = UIScreen.main.bounds.width
        let height = UIScreen.main.bounds.height
        let maxDimension = max(width, height)
        
        switch maxDimension {
        case 0..<700:
            return .compact
        case 700..<900:
            return .regular
        case 900..<1200:
            return .large
        default:
            return .extraLarge
        }
    }
}

/// 响应式间距
struct ResponsiveSpacing {
    static func padding(for size: ScreenSize = .current) -> CGFloat {
        switch size {
        case .compact:
            return 12
        case .regular:
            return 16
        case .large:
            return 20
        case .extraLarge:
            return 24
        }
    }
    
    static func margin(for size: ScreenSize = .current) -> CGFloat {
        switch size {
        case .compact:
            return 8
        case .regular:
            return 12
        case .large:
            return 16
        case .extraLarge:
            return 20
        }
    }
    
    static func cardSpacing(for size: ScreenSize = .current) -> CGFloat {
        switch size {
        case .compact:
            return 8
        case .regular:
            return 12
        case .large:
            return 16
        case .extraLarge:
            return 20
        }
    }
    
    static func sectionSpacing(for size: ScreenSize = .current) -> CGFloat {
        switch size {
        case .compact:
            return 16
        case .regular:
            return 24
        case .large:
            return 32
        case .extraLarge:
            return 40
        }
    }
}

/// 响应式字体
struct ResponsiveFonts {
    static func title(for size: ScreenSize = .current) -> Font {
        switch size {
        case .compact:
            return .title2
        case .regular:
            return .title
        case .large:
            return .largeTitle
        case .extraLarge:
            return .system(size: 36, weight: .bold)
        }
    }
    
    static func headline(for size: ScreenSize = .current) -> Font {
        switch size {
        case .compact:
            return .headline
        case .regular:
            return .title3
        case .large:
            return .title2
        case .extraLarge:
            return .title
        }
    }
    
    static func body(for size: ScreenSize = .current) -> Font {
        switch size {
        case .compact:
            return .footnote
        case .regular:
            return .body
        case .large:
            return .body
        case .extraLarge:
            return .title3
        }
    }
    
    static func caption(for size: ScreenSize = .current) -> Font {
        switch size {
        case .compact:
            return .caption2
        case .regular:
            return .caption
        case .large:
            return .footnote
        case .extraLarge:
            return .body
        }
    }
}

/// 响应式布局
struct ResponsiveLayout {
    static func columns(for size: ScreenSize = .current) -> Int {
        switch size {
        case .compact:
            return 1
        case .regular:
            return 2
        case .large:
            return 2
        case .extraLarge:
            return 3
        }
    }
    
    static func gridColumns(for size: ScreenSize = .current) -> [GridItem] {
        let columnCount = columns(for: size)
        return Array(repeating: GridItem(.flexible(), spacing: ResponsiveSpacing.cardSpacing(for: size)), count: columnCount)
    }
    
    static func cardWidth(for size: ScreenSize = .current) -> CGFloat? {
        switch size {
        case .compact:
            return nil // 使用全宽
        case .regular:
            return 300
        case .large:
            return 350
        case .extraLarge:
            return 400
        }
    }
    
    static func maxWidth(for size: ScreenSize = .current) -> CGFloat {
        switch size {
        case .compact:
            return .infinity
        case .regular:
            return 600
        case .large:
            return 800
        case .extraLarge:
            return 1200
        }
    }
}

/// 响应式修饰符
struct ResponsiveModifier: ViewModifier {
    let screenSize: ScreenSize
    
    init(screenSize: ScreenSize = .current) {
        self.screenSize = screenSize
    }
    
    func body(content: Content) -> some View {
        content
            .padding(ResponsiveSpacing.padding(for: screenSize))
    }
}

/// 响应式容器
struct ResponsiveContainer<Content: View>: View {
    let content: Content
    let screenSize: ScreenSize
    
    init(screenSize: ScreenSize = .current, @ViewBuilder content: () -> Content) {
        self.screenSize = screenSize
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(maxWidth: ResponsiveLayout.maxWidth(for: screenSize))
            .padding(.horizontal, ResponsiveSpacing.margin(for: screenSize))
    }
}

/// 响应式网格
struct ResponsiveGrid<Content: View>: View {
    let content: Content
    let screenSize: ScreenSize
    
    init(screenSize: ScreenSize = .current, @ViewBuilder content: () -> Content) {
        self.screenSize = screenSize
        self.content = content()
    }
    
    var body: some View {
        LazyVGrid(
            columns: ResponsiveLayout.gridColumns(for: screenSize),
            spacing: ResponsiveSpacing.sectionSpacing(for: screenSize)
        ) {
            content
        }
    }
}

/// 响应式卡片
struct ResponsiveCard<Content: View>: View {
    let content: Content
    let screenSize: ScreenSize
    
    init(screenSize: ScreenSize = .current, @ViewBuilder content: () -> Content) {
        self.screenSize = screenSize
        self.content = content()
    }
    
    var body: some View {
        content
            .frame(width: ResponsiveLayout.cardWidth(for: screenSize))
            .padding(ResponsiveSpacing.padding(for: screenSize))
            .background(AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.large))
            .shadow(
                color: AppShadows.primary.color,
                radius: AppShadows.primary.radius,
                x: AppShadows.primary.x,
                y: AppShadows.primary.y
            )
    }
}

/// 自适应文本
struct AdaptiveText: View {
    let text: String
    let style: TextStyle
    let screenSize: ScreenSize
    
    enum TextStyle {
        case title
        case headline
        case body
        case caption
    }
    
    init(_ text: String, style: TextStyle = .body, screenSize: ScreenSize = .current) {
        self.text = text
        self.style = style
        self.screenSize = screenSize
    }
    
    var body: some View {
        Text(text)
            .font(fontForStyle)
            .foregroundColor(AppColors.textPrimary)
    }
    
    private var fontForStyle: Font {
        switch style {
        case .title:
            return ResponsiveFonts.title(for: screenSize)
        case .headline:
            return ResponsiveFonts.headline(for: screenSize)
        case .body:
            return ResponsiveFonts.body(for: screenSize)
        case .caption:
            return ResponsiveFonts.caption(for: screenSize)
        }
    }
}

/// 断点检测
struct BreakpointDetector: View {
    @State private var screenSize: ScreenSize = .current
    let content: (ScreenSize) -> AnyView
    
    init(@ViewBuilder content: @escaping (ScreenSize) -> AnyView) {
        self.content = content
    }
    
    var body: some View {
        GeometryReader { geometry in
            content(screenSizeForGeometry(geometry))
                .onAppear {
                    screenSize = screenSizeForGeometry(geometry)
                }
                .onChange(of: geometry.size, initial: false) { _, newSize in
                    screenSize = screenSizeForGeometry(geometry)
                }
        }
    }
    
    private func screenSizeForGeometry(_ geometry: GeometryProxy) -> ScreenSize {
        let width = geometry.size.width
        
        switch width {
        case 0..<400:
            return .compact
        case 400..<600:
            return .regular
        case 600..<900:
            return .large
        default:
            return .extraLarge
        }
    }
}

/// View扩展 - 响应式方法
extension View {
    /// 应用响应式修饰符
    func responsive(for screenSize: ScreenSize = .current) -> some View {
        modifier(ResponsiveModifier(screenSize: screenSize))
    }
    
    /// 响应式容器包装
    func responsiveContainer(for screenSize: ScreenSize = .current) -> some View {
        ResponsiveContainer(screenSize: screenSize) {
            self
        }
    }
    
    /// 响应式填充
    func responsivePadding(for screenSize: ScreenSize = .current) -> some View {
        padding(ResponsiveSpacing.padding(for: screenSize))
    }
    
    /// 响应式边距
    func responsiveMargin(for screenSize: ScreenSize = .current) -> some View {
        padding(.horizontal, ResponsiveSpacing.margin(for: screenSize))
    }
}

#Preview {
    struct ResponsiveDemo: View {
        var body: some View {
            BreakpointDetector { screenSize in
                AnyView(
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: ResponsiveSpacing.sectionSpacing(for: screenSize)) {
                            AdaptiveText("响应式设计演示", style: .title, screenSize: screenSize)
                            
                            AdaptiveText(
                                "当前屏幕尺寸: \(screenSizeDescription(screenSize))",
                                style: .headline,
                                screenSize: screenSize
                            )
                            
                            ResponsiveGrid(screenSize: screenSize) {
                                ForEach(0..<6, id: \.self) { index in
                                    ResponsiveCard(screenSize: screenSize) {
                                        VStack {
                                            AdaptiveText("卡片 \(index + 1)", style: .headline, screenSize: screenSize)
                                            AdaptiveText("这是一个响应式卡片示例", style: .body, screenSize: screenSize)
                                        }
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: ResponsiveSpacing.cardSpacing(for: screenSize)) {
                                AdaptiveText("响应式信息", style: .headline, screenSize: screenSize)
                                AdaptiveText("列数: \(ResponsiveLayout.columns(for: screenSize))", style: .body, screenSize: screenSize)
                                AdaptiveText("填充: \(Int(ResponsiveSpacing.padding(for: screenSize)))pt", style: .body, screenSize: screenSize)
                                AdaptiveText("边距: \(Int(ResponsiveSpacing.margin(for: screenSize)))pt", style: .body, screenSize: screenSize)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .responsivePadding(for: screenSize)
                            .background(AppColors.surfaceSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
                        }
                        .responsiveContainer(for: screenSize)
                    }
                )
            }
        }
        
        private func screenSizeDescription(_ size: ScreenSize) -> String {
            switch size {
            case .compact:
                return "紧凑型"
            case .regular:
                return "常规型"
            case .large:
                return "大型"
            case .extraLarge:
                return "超大型"
            }
        }
    }
    
    return ResponsiveDemo()
}