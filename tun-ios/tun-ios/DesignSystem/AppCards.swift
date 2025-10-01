//
//  AppCards.swift
//  tun-ios
//
//  Created by AI Assistant
//

import SwiftUI

// MARK: - Card Styles
struct BaseCard<Content: View>: View {
    let content: Content
    let padding: CGFloat
    let cornerRadius: CGFloat
    let shadowRadius: CGFloat
    let backgroundColor: Color
    
    init(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        shadowRadius: CGFloat = 4,
        backgroundColor: Color = .appSurface,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.backgroundColor = backgroundColor
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(backgroundColor)
                    .shadow(
                        color: Color.appShadow.opacity(0.1),
                        radius: shadowRadius,
                        x: 0,
                        y: 2
                    )
            )
    }
}

struct AppGlassCard<Content: View>: View {
    let content: Content
    let padding: CGFloat
    let cornerRadius: CGFloat
    
    init(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.appGlassBorder.opacity(0.3),
                                        Color.appGlassBorder.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
    }
}

struct ElevatedCard<Content: View>: View {
    let content: Content
    let padding: CGFloat
    let cornerRadius: CGFloat
    let elevation: CGFloat
    
    init(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        elevation: CGFloat = 8,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.padding = padding
        self.cornerRadius = cornerRadius
        self.elevation = elevation
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.appSurface)
                    .shadow(
                        color: Color.appShadow.opacity(0.15),
                        radius: elevation,
                        x: 0,
                        y: elevation / 2
                    )
            )
    }
}

struct InteractiveCard<Content: View>: View {
    let content: Content
    let action: () -> Void
    let padding: CGFloat
    let cornerRadius: CGFloat
    @State private var isPressed = false
    
    init(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.action = action
        self.padding = padding
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        Button(action: action) {
            content
                .padding(padding)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.appSurface)
                .shadow(
                    color: Color.appShadow.opacity(0.1),
                    radius: isPressed ? 2 : 4,
                    x: 0,
                    y: isPressed ? 1 : 2
                )
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

// MARK: - Status Cards
struct AppStatusCard<Content: View>: View {
    let content: Content
    let status: StatusType
    let padding: CGFloat
    let cornerRadius: CGFloat
    
    enum StatusType {
        case success
        case warning
        case error
        case info
        
        var color: Color {
            switch self {
            case .success: return .appSuccess
            case .warning: return .appWarning
            case .error: return .appError
            case .info: return .appInfo
            }
        }
        
        var backgroundColor: Color {
            switch self {
            case .success: return .appSuccess.opacity(0.1)
            case .warning: return .appWarning.opacity(0.1)
            case .error: return .appError.opacity(0.1)
            case .info: return .appInfo.opacity(0.1)
            }
        }
    }
    
    init(
        status: StatusType,
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.status = status
        self.padding = padding
        self.cornerRadius = cornerRadius
    }
    
    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(status.backgroundColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(status.color.opacity(0.3), lineWidth: 1)
                    )
            )
    }
}

// MARK: - Card Extensions
extension View {
    func baseCard(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        shadowRadius: CGFloat = 4,
        backgroundColor: Color = .appSurface
    ) -> some View {
        BaseCard(
            padding: padding,
            cornerRadius: cornerRadius,
            shadowRadius: shadowRadius,
            backgroundColor: backgroundColor
        ) {
            self
        }
    }
    
    func glassCard(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium
    ) -> some View {
        AppGlassCard(
            padding: padding,
            cornerRadius: cornerRadius
        ) {
            self
        }
    }
    
    func elevatedCard(
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium,
        elevation: CGFloat = 8
    ) -> some View {
        ElevatedCard(
            padding: padding,
            cornerRadius: cornerRadius,
            elevation: elevation
        ) {
            self
        }
    }
    
    func statusCard(
        status: AppStatusCard<AnyView>.StatusType,
        padding: CGFloat = AppSpacing.medium,
        cornerRadius: CGFloat = AppSpacing.cornerRadius.medium
    ) -> some View {
        AppStatusCard(
            status: status,
            padding: padding,
            cornerRadius: cornerRadius
        ) {
            AnyView(self)
        }
    }
}

// MARK: - Preview
struct AppCards_Previews: PreviewProvider {
    static var previews: some View {
        ScrollView {
            VStack(spacing: AppSpacing.large) {
                // Base Card
                Text("Base Card")
                    .font(.appFont(.headline))
                    .baseCard()
                
                // Glass Card
                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    Text("Glass Card")
                        .font(.appFont(.headline))
                    Text("This is a glass morphism card with blur effect")
                        .font(.appFont(.body))
                        .foregroundColor(.appNeutral600)
                }
                .glassCard()
                
                // Elevated Card
                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    Text("Elevated Card")
                        .font(.appFont(.headline))
                    Text("This card has elevated shadow")
                        .font(.appFont(.body))
                        .foregroundColor(.appNeutral600)
                }
                .elevatedCard(elevation: 12)
                
                // Interactive Card
                InteractiveCard(action: {}) {
                    VStack(alignment: .leading, spacing: AppSpacing.small) {
                        Text("Interactive Card")
                            .font(.appFont(.headline))
                        Text("Tap me for interaction")
                            .font(.appFont(.body))
                            .foregroundColor(.appNeutral600)
                    }
                }
                
                // Status Cards
                VStack(spacing: AppSpacing.medium) {
                    Text("Success Message")
                        .statusCard(status: .success)
                    
                    Text("Warning Message")
                        .statusCard(status: .warning)
                    
                    Text("Error Message")
                        .statusCard(status: .error)
                    
                    Text("Info Message")
                        .statusCard(status: .info)
                }
            }
            .padding(AppSpacing.large)
        }
        .background(Color.appBackground)
    }
}