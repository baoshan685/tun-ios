//
//  MicroInteractions.swift
//  tun-ios
//
//  Created by AI Assistant
//

import SwiftUI

// MARK: - 微交互类型
enum MicroInteractionType {
    case bounce
    case pulse
    case shake
    case scale
    case slide
    case breathe
    case glow
    case rotate
}

// MARK: - 微交互强度
enum MicroInteractionIntensity {
    case subtle
    case normal
    case strong
    
    var scaleAmount: CGFloat {
        switch self {
        case .subtle: return 0.98
        case .normal: return 0.95
        case .strong: return 0.9
        }
    }
    
    var offsetAmount: CGFloat {
        switch self {
        case .subtle: return 2
        case .normal: return 5
        case .strong: return 10
        }
    }
    
    var rotationAmount: Double {
        switch self {
        case .subtle: return 2
        case .normal: return 5
        case .strong: return 10
        }
    }
}

// MARK: - 微交互修饰符
struct MicroInteractionModifier: ViewModifier {
    let type: MicroInteractionType
    let trigger: Bool
    let intensity: MicroInteractionIntensity
    let duration: Double
    
    @State private var isAnimating = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scaleEffect)
            .offset(x: offsetX, y: offsetY)
            .rotationEffect(.degrees(rotationEffect))
            .opacity(opacityEffect)
            .animation(animation, value: isAnimating)
            .onChange(of: trigger, initial: false) { _, _ in
                performAnimation()
            }
    }
    
    private var scaleEffect: CGFloat {
        switch type {
        case .bounce, .scale:
            return isAnimating ? intensity.scaleAmount : 1.0
        case .pulse:
            return isAnimating ? 1.1 : 1.0
        case .breathe:
            return isAnimating ? 1.05 : 1.0
        default:
            return 1.0
        }
    }
    
    private var offsetX: CGFloat {
        switch type {
        case .shake:
            return isAnimating ? intensity.offsetAmount : 0
        case .slide:
            return isAnimating ? intensity.offsetAmount : 0
        default:
            return 0
        }
    }
    
    private var offsetY: CGFloat {
        switch type {
        case .bounce:
            return isAnimating ? -intensity.offsetAmount : 0
        default:
            return 0
        }
    }
    
    private var rotationEffect: Double {
        switch type {
        case .rotate:
            return isAnimating ? intensity.rotationAmount : 0
        default:
            return 0
        }
    }
    
    private var opacityEffect: Double {
        switch type {
        case .glow:
            return isAnimating ? 0.8 : 1.0
        default:
            return 1.0
        }
    }
    
    private var animation: Animation {
        switch type {
        case .bounce:
            return .spring(response: 0.3, dampingFraction: 0.6, blendDuration: 0)
        case .pulse, .breathe:
            return .easeInOut(duration: duration).repeatForever(autoreverses: true)
        case .shake:
            return .easeInOut(duration: 0.1).repeatCount(3, autoreverses: true)
        case .scale:
            return .easeInOut(duration: duration)
        case .slide:
            return .spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0)
        case .glow:
            return .easeInOut(duration: duration).repeatForever(autoreverses: true)
        case .rotate:
            return .easeInOut(duration: duration)
        }
    }
    
    private func performAnimation() {
        switch type {
        case .pulse, .breathe, .glow:
            // 持续动画
            isAnimating.toggle()
        case .shake:
            // 短暂震动
            withAnimation {
                isAnimating = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isAnimating = false
            }
        default:
            // 单次动画
            withAnimation {
                isAnimating = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                withAnimation {
                    isAnimating = false
                }
            }
        }
    }
}

// MARK: - 触觉反馈
struct HapticFeedback {
    static func light() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
        impactFeedback.impactOccurred()
    }
    
    static func medium() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
    
    static func heavy() {
        let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
        impactFeedback.impactOccurred()
    }
    
    static func success() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.success)
    }
    
    static func warning() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.warning)
    }
    
    static func error() {
        let notificationFeedback = UINotificationFeedbackGenerator()
        notificationFeedback.notificationOccurred(.error)
    }
}

// MARK: - View扩展
extension View {
    func microInteraction(
        _ type: MicroInteractionType,
        trigger: Bool = false,
        intensity: MicroInteractionIntensity = .normal,
        duration: Double = 0.3
    ) -> some View {
        self.modifier(
            MicroInteractionModifier(
                type: type,
                trigger: trigger,
                intensity: intensity,
                duration: duration
            )
        )
    }
}

// MARK: - 预览
struct MicroInteractions_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 30) {
            // Bounce效果
            Button("Bounce") {
                // Action
            }
            .padding()
            .background(AppColors.primary)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .microInteraction(.bounce, trigger: false)
            
            // Pulse效果
            Circle()
                .fill(AppColors.secondary)
                .frame(width: 50, height: 50)
                .microInteraction(.pulse, trigger: true)
            
            // Scale效果
            RoundedRectangle(cornerRadius: 8)
                .fill(AppColors.accent)
                .frame(width: 100, height: 60)
                .microInteraction(.scale, trigger: false)
            
            // Shake效果
            Text("Shake Me!")
                .padding()
                .background(AppColors.warning)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .microInteraction(.shake, trigger: false)
        }
        .padding()
        .background(AppColors.background)
    }
}