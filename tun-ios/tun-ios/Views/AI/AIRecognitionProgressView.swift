import SwiftUI

struct AIRecognitionProgressView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var rotationAngle: Double = 0
    @State private var outerRotationAngle: Double = 0
    @State private var itemRecognitionProgress: Double = 1.0
    @State private var categoryMatchingProgress: Double = 0.85
    @State private var informationExtractionProgress: Double = 0.92
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景渐变
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "f8fafc"),
                        Color(hex: "eff6ff").opacity(0.3)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 顶部导航栏
                    navigationHeader
                    
                    // 主要内容区域
                    ScrollView {
                        VStack(spacing: 0) {
                            // 中央识别动画区域
                            recognitionAnimationArea
                            
                            // 识别进度区域
                            progressSection
                                .padding(.horizontal, 34)
                                .padding(.top, 52)
                            
                            // 智能识别说明卡片
                            intelligentRecognitionCard
                                .padding(.horizontal, 16)
                                .padding(.top, 24)
                            
                            Spacer(minLength: 100)
                        }
                    }
                    
                    Spacer()
                }
                
                // 底部导航栏
                VStack {
                    Spacer()
                    bottomNavigationBar
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            startAnimations()
        }
    }
    
    // MARK: - 顶部导航栏
    private var navigationHeader: some View {
        HStack {
            // 返回按钮
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(hex: "0f172b"))
                    .frame(width: 28, height: 28)
            }
            
            // 标题
            Text("AI识别中...")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(hex: "0f172b"))
                .padding(.leading, 12)
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.white)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(hex: "e2e8f0")),
            alignment: .bottom
        )
    }
    
    // MARK: - 中央识别动画区域
    private var recognitionAnimationArea: some View {
        VStack(spacing: 0) {
            // 动画圆环区域
            ZStack {
                // 最外层圆环（几乎透明）
                Circle()
                    .stroke(Color(hex: "51a2ff"), lineWidth: 3)
                    .frame(width: 224, height: 224)
                    .opacity(0.0003)
                    .rotationEffect(.degrees(outerRotationAngle))
                
                // 中层圆环（半透明）
                Circle()
                    .stroke(Color(hex: "bedbff"), lineWidth: 3)
                    .frame(width: 128, height: 128)
                    .opacity(0.92)
                
                // 内层圆环（主要）
                Circle()
                    .stroke(Color(hex: "155dfc"), lineWidth: 3)
                    .frame(width: 106, height: 106)
                    .rotationEffect(.degrees(rotationAngle))
                
                // 中心AI图标
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 64, height: 64)
                    
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundColor(Color(hex: "155dfc"))
                }
            }
            .padding(.top, 37)
            
            // 文字说明
            VStack(spacing: 8) {
                Text("AI正在识别中...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "0f172b"))
                
                Text("正在分析图片内容，识别物品信息")
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "62748e"))
            }
            .padding(.top, 28)
        }
    }
    
    // MARK: - 识别进度区域
    private var progressSection: some View {
        VStack(spacing: 12) {
            // 物品识别
            progressItem(
                title: "物品识别",
                progress: itemRecognitionProgress,
                percentage: "100%"
            )
            
            // 分类匹配
            progressItem(
                title: "分类匹配",
                progress: categoryMatchingProgress,
                percentage: "85%"
            )
            
            // 信息提取
            progressItem(
                title: "信息提取",
                progress: informationExtractionProgress,
                percentage: "92%"
            )
        }
    }
    
    private func progressItem(title: String, progress: Double, percentage: String) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "45556c"))
                
                Spacer()
                
                Text(percentage)
                    .font(.system(size: 14))
                    .foregroundColor(Color(hex: "155dfc"))
            }
            
            // 进度条
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: "e2e8f0"))
                        .frame(height: 8)
                    
                    // 进度
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(hex: "155dfc"))
                        .frame(width: geometry.size.width * progress, height: 8)
                }
            }
            .frame(height: 8)
        }
    }
    
    // MARK: - 智能识别说明卡片
    private var intelligentRecognitionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                // AI图标
                ZStack {
                    Circle()
                        .fill(Color(hex: "dbeafe"))
                        .frame(width: 24, height: 24)
                    
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "155dfc"))
                }
                
                Text("智能识别")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "0f172b"))
                
                Spacer()
            }
            
            Text("AI正在识别物品的名称、分类、规格等信息，请稍等片刻")
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "45556c"))
                .lineLimit(nil)
                .multilineTextAlignment(.leading)
                .padding(.top, 1)
        }
        .padding(16)
        .background(Color(hex: "eff6ff"))
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(hex: "dbeafe"), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }
    
    // MARK: - 底部导航栏
    private var bottomNavigationBar: some View {
        HStack(spacing: 0) {
            // 我的家
            bottomNavItem(
                icon: "house",
                title: "我的家",
                isSelected: false
            )
            
            // 物品管理
            bottomNavItem(
                icon: "cube.box",
                title: "物品管理",
                isSelected: false
            )
            
            // 添加（选中状态）
            bottomNavItem(
                icon: "plus",
                title: "添加",
                isSelected: true
            )
            
            // 统计分析
            bottomNavItem(
                icon: "chart.bar",
                title: "统计分析",
                isSelected: false
            )
            
            // 我的
            bottomNavItem(
                icon: "person",
                title: "我的",
                isSelected: false
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 0)
        .background(
            Color.white.opacity(0.95)
                .overlay(
                    Rectangle()
                        .frame(height: 1)
                        .foregroundColor(Color(hex: "e2e8f0").opacity(0.5)),
                    alignment: .top
                )
        )
        .shadow(color: Color.black.opacity(0.25), radius: 25, x: 0, y: -12)
    }
    
    private func bottomNavItem(icon: String, title: String, isSelected: Bool) -> some View {
        VStack(spacing: isSelected ? 4 : 6) {
            ZStack {
                if isSelected {
                    // 选中状态的渐变背景
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(hex: "2b7fff"),
                                    Color(hex: "9810fa")
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 46, height: 46)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white)
                } else {
                    // 未选中状态
                    RoundedRectangle(cornerRadius: 32)
                        .fill(Color.clear)
                        .frame(width: 42, height: 42)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(Color(hex: "62748e"))
                }
            }
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? Color(hex: "155dfc") : Color(hex: "62748e"))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80)
    }
    
    // MARK: - 动画控制
    private func startAnimations() {
        // 内层圆环旋转动画
        withAnimation(
            Animation.linear(duration: 2.0)
                .repeatForever(autoreverses: false)
        ) {
            rotationAngle = 360
        }
        
        // 外层圆环反向旋转动画
        withAnimation(
            Animation.linear(duration: 3.0)
                .repeatForever(autoreverses: false)
        ) {
            outerRotationAngle = -360
        }
    }
}



// MARK: - Preview
struct AIRecognitionProgressView_Previews: PreviewProvider {
    static var previews: some View {
        AIRecognitionProgressView()
    }
}