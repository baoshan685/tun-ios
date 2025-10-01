import SwiftUI

struct AIRecognitionConfirmView: View {
    @Environment(\.presentationMode) var presentationMode
    @State private var capturedImage: UIImage?
    @State private var isRecognizing = false
    @State private var showingImagePicker = false
    @State private var showingCamera = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景渐变
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.97, green: 0.98, blue: 0.99), // #f8fafc
                        Color(red: 0.94, green: 0.96, blue: 1.0).opacity(0.3) // #eff6ff4d
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 顶部导航栏
                    topNavigationBar
                    
                    // 主要内容区域
                    ScrollView {
                        VStack(spacing: 24) {
                            // 拍摄结果区域
                            captureResultSection
                            
                            // 准备识别区域
                            preparationSection
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 24)
                    }
                    
                    Spacer()
                    
                    // 底部导航栏
                    bottomNavigationBar
                }
            }
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker(selectedImage: $capturedImage)
        }
        .sheet(isPresented: $showingCamera) {
            CameraView(selectedImage: $capturedImage)
        }
        .fullScreenCover(isPresented: $showingEditView) {
            if let result = recognitionResult {
                AIEditItemView(
                    capturedImage: capturedImage,
                    recognitionResult: result
                )
            }
        }
    }
    
    // MARK: - 顶部导航栏
    private var topNavigationBar: some View {
        HStack {
            // 返回按钮
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                    .frame(width: 28, height: 28)
            }
            
            Spacer()
            
            // 标题
            Text("确认信息")
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
            
            Spacer()
            
            // 开始识别按钮
            Button(action: {
                startRecognition()
            }) {
                Text("开始识别")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 0.95, green: 0.96, blue: 0.97)), // #f1f5f9
            alignment: .bottom
        )
    }
    
    // MARK: - 拍摄结果区域
    private var captureResultSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            HStack {
                Text("拍摄结果")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                Spacer()
            }
            
            // 图片显示区域
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
                    .frame(height: 192)
                
                if let image = capturedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 192)
                        .clipped()
                        .cornerRadius(20)
                } else {
                    VStack {
                        Image(systemName: "camera")
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                        Text("暂无图片")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            // 按钮区域
            HStack(spacing: 16) {
                // 重新拍照按钮
                Button(action: {
                    showingCamera = true
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 16))
                        Text("重新拍照")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(Color(red: 0.19, green: 0.25, blue: 0.35)) // #314158
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.95, green: 0.96, blue: 0.97)) // #f1f5f9
                    .cornerRadius(20)
                }
                
                // 开始识别按钮
                Button(action: {
                    startRecognition()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "bolt")
                            .font(.system(size: 16))
                        Text("开始识别")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                    .cornerRadius(20)
                }
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(28)
        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.95, green: 0.96, blue: 0.97), lineWidth: 1) // #f1f5f9
        )
    }
    
    // MARK: - 准备识别区域
    private var preparationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题区域
            HStack(spacing: 12) {
                // 图标
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(red: 0.86, green: 0.92, blue: 1.0)) // #dbeafe
                        .frame(width: 32, height: 32)
                    
                    Image(systemName: "bolt")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                }
                
                Text("准备识别")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(red: 0.06, green: 0.09, blue: 0.17)) // #0f172b
                
                Spacer()
            }
            
            // 说明文字
            Text("图片上传成功！点击\"开始识别\"让AI自动分析物品信息。")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.27, green: 0.33, blue: 0.42)) // #45556c
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
            
            // 功能说明
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                
                Text("AI将识别物品名称、分类、规格等详细信息")
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                
                Spacer()
            }
        }
        .padding(24)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.94, green: 0.96, blue: 1.0), // #eff6ff
                    Color(red: 0.98, green: 0.96, blue: 1.0)  // #faf5ff
                ]),
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(28)
        .overlay(
            RoundedRectangle(cornerRadius: 28)
                .stroke(Color(red: 0.86, green: 0.92, blue: 1.0), lineWidth: 1) // #dbeafe
        )
    }
    
    // MARK: - 底部导航栏
    private var bottomNavigationBar: some View {
        VStack(spacing: 0) {
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(red: 0.89, green: 0.91, blue: 0.94).opacity(0.5)) // #e2e8f080
            
            HStack {
                // 我的家
                NavigationTabItem(
                    icon: "house",
                    title: "我的家",
                    isSelected: false
                )
                
                Spacer()
                
                // 物品管理
                NavigationTabItem(
                    icon: "cube.box",
                    title: "物品管理",
                    isSelected: false
                )
                
                Spacer()
                
                // 添加 (当前选中)
                VStack(spacing: 4) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 32)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.17, green: 0.5, blue: 1.0), // #2b7fff
                                        Color(red: 0.6, green: 0.06, blue: 0.98)  // #9810fa
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 46, height: 46)
                            .shadow(color: .black.opacity(0.1), radius: 15, x: 0, y: 10)
                        
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    Text("添加")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color(red: 0.08, green: 0.36, blue: 0.99)) // #155dfc
                }
                
                Spacer()
                
                // 统计分析
                NavigationTabItem(
                    icon: "chart.bar",
                    title: "统计分析",
                    isSelected: false
                )
                
                Spacer()
                
                // 我的
                NavigationTabItem(
                    icon: "person",
                    title: "我的",
                    isSelected: false
                )
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 34) // 为 iPhone 底部安全区域留出空间
        }
        .background(Color.white.opacity(0.95))
        .shadow(color: .black.opacity(0.25), radius: 50, x: 0, y: 25)
    }
    
    // MARK: - 功能方法
    private func startRecognition() {
        guard capturedImage != nil else {
            // 如果没有图片，提示用户先拍照
            return
        }

        isRecognizing = true

        // 导航到识别结果页面
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isRecognizing = false

            // 使用导航到新的识别结果页面
            if let image = capturedImage {
                showRecognitionResult(image: image)
            }
        }
    }

    @State private var showingEditView = false
    @State private var recognitionResult: AIRecognitionResult?

    private func showRecognitionResult(image: UIImage) {
        // 模拟AI识别结果
        recognitionResult = AIRecognitionResult(
            name: "纯牛奶",
            category: "食品",
            brand: "伊利",
            suggestedPrice: 12.5,
            quantity: 1.0,
            unit: "盒",
            location: "冰箱",
            confidence: 0.95,
            productionDate: nil,
            shelfLife: nil,
            shelfLifeUnit: nil,
            expiryDate: nil,
            consumptionRate: nil,
            aiRecognition: nil
        )

        // 显示编辑页面
        showingEditView = true
    }
}

// MARK: - 导航标签项组件
struct NavigationTabItem: View {
    let icon: String
    let title: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(isSelected ? Color(red: 0.08, green: 0.36, blue: 0.99) : Color(red: 0.39, green: 0.46, blue: 0.56)) // #155dfc : #62748e
                .frame(height: 22)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? Color(red: 0.08, green: 0.36, blue: 0.99) : Color(red: 0.39, green: 0.46, blue: 0.56)) // #155dfc : #62748e
        }
        .frame(width: 71, height: 80)
    }
}



// MARK: - 预览
struct AIRecognitionConfirmView_Previews: PreviewProvider {
    static var previews: some View {
        AIRecognitionConfirmView()
    }
}