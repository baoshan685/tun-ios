import SwiftUI

/// 应用间距系统
struct AppSpacing {
    // MARK: - 基础间距单位
    static let unit: CGFloat = 4
    
    // MARK: - 标准间距
    static let xs: CGFloat = unit * 1      // 4pt
    static let sm: CGFloat = unit * 2      // 8pt
    static let md: CGFloat = unit * 3      // 12pt
    static let lg: CGFloat = unit * 4      // 16pt
    static let xl: CGFloat = unit * 5      // 20pt
    static let xxl: CGFloat = unit * 6     // 24pt
    static let xxxl: CGFloat = unit * 8    // 32pt
    
    // MARK: - 语义化间距
    static let tiny = xs                   // 4pt
    static let small = sm                  // 8pt
    static let medium = md                 // 12pt
    static let large = lg                  // 16pt
    static let extraLarge = xl             // 20pt
    static let huge = xxl                  // 24pt
    static let massive = xxxl              // 32pt
    
    // MARK: - 组件间距
    static let componentPadding = lg       // 16pt
    static let cardPadding = lg            // 16pt
    static let buttonPadding = md          // 12pt
    static let sectionSpacing = xxl        // 24pt
    static let itemSpacing = md            // 12pt
    
    // MARK: - 页面间距
    static let screenPadding = lg          // 16pt
    static let safeAreaPadding = sm        // 8pt
    static let navigationSpacing = md      // 12pt
    static let tabBarSpacing = sm          // 8pt
    
    // MARK: - 内容间距
    static let textLineSpacing = xs        // 4pt
    static let paragraphSpacing = md       // 12pt
    static let titleSpacing = lg           // 16pt
    static let subtitleSpacing = sm        // 8pt
    
    // MARK: - 交互元素间距
    static let touchTargetMinSize: CGFloat = 44  // 最小触摸目标尺寸
    static let buttonMinHeight: CGFloat = 44     // 按钮最小高度
    static let inputFieldHeight: CGFloat = 44    // 输入框高度
    static let listRowHeight: CGFloat = 60       // 列表行高度
    
    // MARK: - 卡片间距
    static let cardInternalPadding = lg     // 16pt
    static let cardExternalMargin = md      // 12pt
    static let cardCornerRadius = sm        // 8pt
    
    // MARK: - 网格间距
    static let gridSpacing = md            // 12pt
    static let gridItemPadding = sm        // 8pt
    
    // MARK: - 响应式间距
    static func responsive(_ base: CGFloat, scale: CGFloat = 1.0) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let scaleFactor = min(screenWidth / 375.0, 1.2) // 基于iPhone X尺寸
        return base * scaleFactor * scale
    }
    
    // MARK: - 设备特定间距
    static var devicePadding: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        switch screenWidth {
        case 0..<375:  // iPhone SE
            return md
        case 375..<414: // iPhone 标准尺寸
            return lg
        case 414..<768: // iPhone Plus/Max
            return xl
        default:        // iPad
            return xxl
        }
    }
    
    static var sectionPadding: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return screenWidth > 768 ? xxxl : xxl
    }
}

/// 圆角半径系统
struct AppCornerRadius {
    static let none: CGFloat = 0
    static let small: CGFloat = 4
    static let medium: CGFloat = 8
    static let large: CGFloat = 12
    static let extraLarge: CGFloat = 16
    static let round: CGFloat = 20
    static let circle: CGFloat = 50  // 用于圆形元素
    
    // MARK: - 组件特定圆角
    static let button = medium         // 8pt
    static let card = large           // 12pt
    static let modal = extraLarge     // 16pt
    static let badge = round          // 20pt
    static let avatar = circle        // 50pt
    static let textField = medium     // 8pt
}

// MARK: - AppSpacing圆角半径扩展
extension AppSpacing {
    static let cornerRadius = AppCornerRadius.self
}

/// 阴影系统
struct AppShadow {
    // MARK: - 按钮特定阴影
    static let buttonPressed = Shadow(
        color: AppColors.shadow.opacity(0.2),
        radius: 1,
        x: 0,
        y: 1
    )
    static let none = Shadow(color: .clear, radius: 0, x: 0, y: 0)
    
    static let small = Shadow(
        color: AppColors.shadow,
        radius: 2,
        x: 0,
        y: 1
    )
    
    static let medium = Shadow(
        color: AppColors.shadow,
        radius: 4,
        x: 0,
        y: 2
    )
    
    static let large = Shadow(
        color: AppColors.shadow,
        radius: 8,
        x: 0,
        y: 4
    )
    
    static let extraLarge = Shadow(
        color: AppColors.shadow,
        radius: 16,
        x: 0,
        y: 8
    )
    
    // MARK: - 组件特定阴影
    static let card = medium
    static let button = small
    static let modal = extraLarge
    static let floating = large
    
    // MARK: - 交互状态阴影
    static let cardHover = Shadow(
        color: AppColors.shadow,
        radius: 6,
        x: 0,
        y: 3
    )
    
    static let light = Shadow(
        color: AppColors.shadow.opacity(0.1),
        radius: 1,
        x: 0,
        y: 1
    )
    
    static let primary = Shadow(color: .black.opacity(0.12), radius: 6, x: 0, y: 3)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - 间距修饰符
struct PaddingModifier: ViewModifier {
    let edges: Edge.Set
    let length: CGFloat?
    
    func body(content: Content) -> some View {
        content.padding(edges, length)
    }
}

struct MarginModifier: ViewModifier {
    let edges: Edge.Set
    let length: CGFloat
    
    func body(content: Content) -> some View {
        content.padding(edges, length)
    }
}

// MARK: - EdgeInsets扩展
extension EdgeInsets {
    static let card = EdgeInsets(
        top: AppSpacing.cardPadding,
        leading: AppSpacing.cardPadding,
        bottom: AppSpacing.cardPadding,
        trailing: AppSpacing.cardPadding
    )
    
    static let component = EdgeInsets(
        top: AppSpacing.componentPadding,
        leading: AppSpacing.componentPadding,
        bottom: AppSpacing.componentPadding,
        trailing: AppSpacing.componentPadding
    )
    
    static let screen = EdgeInsets(
        top: AppSpacing.screenPadding,
        leading: AppSpacing.screenPadding,
        bottom: AppSpacing.screenPadding,
        trailing: AppSpacing.screenPadding
    )
}

// MARK: - View扩展
extension View {
    // MARK: - 语义化间距方法
    func paddingTiny(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.tiny)
    }
    
    func paddingSmall(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.small)
    }
    
    func paddingMedium(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.medium)
    }
    
    func paddingLarge(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.large)
    }
    
    func paddingExtraLarge(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.extraLarge)
    }
    
    func paddingHuge(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.huge)
    }
    
    func paddingMassive(_ edges: Edge.Set = .all) -> some View {
        padding(edges, AppSpacing.massive)
    }
    
    // MARK: - 组件特定间距
    func screenPadding() -> some View {
        padding(.horizontal, AppSpacing.screenPadding)
    }
    
    func cardPadding() -> some View {
        padding(AppSpacing.cardPadding)
    }
    
    func componentPadding() -> some View {
        padding(AppSpacing.componentPadding)
    }
    
    func sectionSpacing() -> some View {
        padding(.vertical, AppSpacing.sectionSpacing)
    }
    
    // MARK: - 响应式间距
    func responsivePadding(_ base: CGFloat, scale: CGFloat = 1.0) -> some View {
        padding(AppSpacing.responsive(base, scale: scale))
    }
    
    func devicePadding() -> some View {
        padding(.horizontal, AppSpacing.devicePadding)
    }
    
    // MARK: - 圆角方法
    func customCornerRadius(_ radius: CGFloat, corners: UIRectCorner = .allCorners) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    func cardCornerRadius() -> some View {
        customCornerRadius(AppCornerRadius.card)
    }
    
    func buttonCornerRadius() -> some View {
        customCornerRadius(AppCornerRadius.button)
    }
    
    func modalCornerRadius() -> some View {
        customCornerRadius(AppCornerRadius.modal)
    }
    
    // MARK: - 阴影方法
    func applyShadow(_ shadow: Shadow) -> some View {
        self.shadow(
            color: shadow.color,
            radius: shadow.radius,
            x: shadow.x,
            y: shadow.y
        )
    }
    
    func cardShadow() -> some View {
        applyShadow(AppShadow.card)
    }
    
    func buttonShadow() -> some View {
        applyShadow(AppShadow.button)
    }
    
    func modalShadow() -> some View {
        applyShadow(AppShadow.modal)
    }
    
    func floatingShadow() -> some View {
        applyShadow(AppShadow.floating)
    }
}

// MARK: - 自定义圆角形状
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    struct SpacingDemo: View {
        var body: some View {
            ScrollView {
                VStack(spacing: AppSpacing.sectionSpacing) {
                    Text("间距系统演示")
                        .textStyle(.heroTitle)
                        .screenPadding()
                    
                    // 间距演示
                    VStack(alignment: .leading, spacing: AppSpacing.medium) {
                        Text("标准间距")
                            .textStyle(.sectionTitle)
                        
                        VStack(spacing: AppSpacing.small) {
                            SpacingItem("Tiny (4pt)", spacing: AppSpacing.tiny)
                            SpacingItem("Small (8pt)", spacing: AppSpacing.small)
                            SpacingItem("Medium (12pt)", spacing: AppSpacing.medium)
                            SpacingItem("Large (16pt)", spacing: AppSpacing.large)
                            SpacingItem("Extra Large (20pt)", spacing: AppSpacing.extraLarge)
                            SpacingItem("Huge (24pt)", spacing: AppSpacing.huge)
                            SpacingItem("Massive (32pt)", spacing: AppSpacing.massive)
                        }
                    }
                    .screenPadding()
                    
                    // 圆角演示
                    VStack(alignment: .leading, spacing: AppSpacing.medium) {
                        Text("圆角系统")
                            .textStyle(.sectionTitle)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: AppSpacing.medium) {
                            CornerRadiusItem("Small (4pt)", radius: AppCornerRadius.small)
                            CornerRadiusItem("Medium (8pt)", radius: AppCornerRadius.medium)
                            CornerRadiusItem("Large (12pt)", radius: AppCornerRadius.large)
                            CornerRadiusItem("Extra Large (16pt)", radius: AppCornerRadius.extraLarge)
                        }
                    }
                    .screenPadding()
                    
                    // 阴影演示
                    VStack(alignment: .leading, spacing: AppSpacing.medium) {
                        Text("阴影系统")
                            .textStyle(.sectionTitle)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: AppSpacing.large) {
                            ShadowItem("Small", shadow: AppShadow.small)
                            ShadowItem("Medium", shadow: AppShadow.medium)
                            ShadowItem("Large", shadow: AppShadow.large)
                            ShadowItem("Extra Large", shadow: AppShadow.extraLarge)
                        }
                    }
                    .screenPadding()
                }
            }
        }
    }
    
    struct SpacingItem: View {
        let title: String
        let spacing: CGFloat
        
        init(_ title: String, spacing: CGFloat) {
            self.title = title
            self.spacing = spacing
        }
        
        var body: some View {
            HStack {
                Text(title)
                    .textStyle(.bodyText)
                
                Spacer()
                
                Rectangle()
                    .fill(AppColors.primary)
                    .frame(width: spacing, height: 20)
                    .cornerRadius(2)
            }
            .cardPadding()
            .background(AppColors.surface)
            .cardCornerRadius()
            .cardShadow()
        }
    }
    
    struct CornerRadiusItem: View {
        let title: String
        let radius: CGFloat
        
        init(_ title: String, radius: CGFloat) {
            self.title = title
            self.radius = radius
        }
        
        var body: some View {
            VStack {
                Rectangle()
                    .fill(AppColors.primary)
                    .frame(height: 60)
                    .cornerRadius(radius)
                
                Text(title)
                    .textStyle(.captionText)
            }
            .cardPadding()
            .background(AppColors.surface)
            .cardCornerRadius()
            .cardShadow()
        }
    }
    
    struct ShadowItem: View {
        let title: String
        let shadow: Shadow
        
        init(_ title: String, shadow: Shadow) {
            self.title = title
            self.shadow = shadow
        }
        
        var body: some View {
            VStack {
                Rectangle()
                    .fill(AppColors.surface)
                    .frame(height: 60)
                    .applyShadow(shadow)
                
                Text(title)
                    .textStyle(.captionText)
            }
            .cardPadding()
        }
    }
    
    return SpacingDemo()
}

// MARK: - 类型别名
typealias AppShadows = AppShadow
typealias ShadowStyle = Shadow