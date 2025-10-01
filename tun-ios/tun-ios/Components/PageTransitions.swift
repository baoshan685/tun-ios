import SwiftUI

/// 页面转场动画类型
enum PageTransition {
    case slide
    case fade
    case scale
    case push
    case cover
    case flip
}

/// 页面转场方向
enum TransitionDirection {
    case leading
    case trailing
    case top
    case bottom
}

/// 页面转场动画修饰符
struct PageTransitionModifier: ViewModifier {
    let transition: PageTransition
    let direction: TransitionDirection
    let duration: Double
    
    init(
        transition: PageTransition = .slide,
        direction: TransitionDirection = .trailing,
        duration: Double = 0.3
    ) {
        self.transition = transition
        self.direction = direction
        self.duration = duration
    }
    
    func body(content: Content) -> some View {
        content
            .transition(makeTransition())
    }
    
    private func makeTransition() -> AnyTransition {
        switch transition {
        case .slide:
            return .asymmetric(
                insertion: .move(edge: insertionEdge),
                removal: .move(edge: removalEdge)
            )
            
        case .fade:
            return .opacity
            
        case .scale:
            return .scale(scale: 0.8).combined(with: .opacity)
            
        case .push:
            return .asymmetric(
                insertion: .move(edge: insertionEdge).combined(with: .opacity),
                removal: .move(edge: removalEdge).combined(with: .opacity)
            )
            
        case .cover:
            return .asymmetric(
                insertion: .move(edge: insertionEdge),
                removal: .scale(scale: 0.95).combined(with: .opacity)
            )
            
        case .flip:
            return .asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            )
        }
    }
    
    private var insertionEdge: Edge {
        switch direction {
        case .leading: return .leading
        case .trailing: return .trailing
        case .top: return .top
        case .bottom: return .bottom
        }
    }
    
    private var removalEdge: Edge {
        switch direction {
        case .leading: return .trailing
        case .trailing: return .leading
        case .top: return .bottom
        case .bottom: return .top
        }
    }
}

/// 页面转场容器
struct PageTransitionContainer<Content: View>: View {
    let content: Content
    let transition: PageTransition
    let direction: TransitionDirection
    let duration: Double
    
    @State private var isPresented = false
    
    init(
        transition: PageTransition = .slide,
        direction: TransitionDirection = .trailing,
        duration: Double = 0.3,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.transition = transition
        self.direction = direction
        self.duration = duration
    }
    
    var body: some View {
        content
            .modifier(
                PageTransitionModifier(
                    transition: transition,
                    direction: direction,
                    duration: duration
                )
            )
            .animation(
                .easeInOut(duration: duration),
                value: isPresented
            )
            .onAppear {
                isPresented = true
            }
    }
}

/// 自定义导航转场
struct CustomNavigationTransition: ViewModifier {
    let isActive: Bool
    let transition: PageTransition
    
    func body(content: Content) -> some View {
        content
            .opacity(isActive ? 1 : 0)
            .scaleEffect(isActive ? 1 : 0.95)
            .offset(x: isActive ? 0 : 20)
            .animation(
                .spring(response: 0.5, dampingFraction: 0.8),
                value: isActive
            )
    }
}

/// 模态转场动画
struct ModalTransition: ViewModifier {
    let isPresented: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPresented ? 1 : 0.1)
            .opacity(isPresented ? 1 : 0)
            .animation(
                .spring(response: 0.4, dampingFraction: 0.8),
                value: isPresented
            )
    }
}

/// 卡片翻转动画
struct CardFlipTransition: ViewModifier {
    let isFlipped: Bool
    
    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(isFlipped ? 180 : 0))
            .animation(
                .easeInOut(duration: 0.6),
                value: isFlipped
            )
    }
}

/// View扩展 - 便捷的转场方法
extension View {
    /// 应用页面转场动画
    func pageTransition(
        _ transition: PageTransition = .slide,
        direction: TransitionDirection = .trailing,
        duration: Double = 0.3
    ) -> some View {
        modifier(
            PageTransitionModifier(
                transition: transition,
                direction: direction,
                duration: duration
            )
        )
    }
    
    /// 应用自定义导航转场
    func navigationTransition(
        isActive: Bool,
        transition: PageTransition = .slide
    ) -> some View {
        modifier(
            CustomNavigationTransition(
                isActive: isActive,
                transition: transition
            )
        )
    }
    
    /// 应用模态转场
    func modalTransition(isPresented: Bool) -> some View {
        modifier(ModalTransition(isPresented: isPresented))
    }
    
    /// 应用卡片翻转转场
    func cardFlip(isFlipped: Bool) -> some View {
        modifier(CardFlipTransition(isFlipped: isFlipped))
    }
}

#Preview {
    struct TransitionDemo: View {
        @State private var currentPage = 0
        @State private var showModal = false
        @State private var isFlipped = false
        
        var body: some View {
            VStack(spacing: 20) {
                // 页面切换演示
                TabView(selection: $currentPage) {
                    VStack {
                        Text("页面 1")
                            .font(.largeTitle)
                            .foregroundColor(AppColors.primary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.surface)
                    .pageTransition(.slide, direction: .trailing)
                    .tag(0)
                    
                    VStack {
                        Text("页面 2")
                            .font(.largeTitle)
                            .foregroundColor(AppColors.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.surfaceSecondary)
                    .pageTransition(.fade)
                    .tag(1)
                    
                    VStack {
                        Text("页面 3")
                            .font(.largeTitle)
                            .foregroundColor(AppColors.accent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppColors.surfaceTertiary)
                    .pageTransition(.scale)
                    .tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .frame(height: 200)
                
                // 控制按钮
                HStack(spacing: 15) {
                    Button("显示模态") {
                        showModal.toggle()
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding()
                    .background(AppColors.primary)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
                    
                    Button("翻转卡片") {
                        isFlipped.toggle()
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding()
                    .background(AppColors.secondary)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
                    .cardFlip(isFlipped: isFlipped)
                }
            }
            .padding()
            .sheet(isPresented: $showModal) {
                VStack {
                    Text("模态页面")
                        .font(.title)
                        .padding()
                    
                    Button("关闭") {
                        showModal = false
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding()
                    .background(AppColors.accent)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
                }
                .modalTransition(isPresented: showModal)
            }
        }
    }
    
    return TransitionDemo()
}