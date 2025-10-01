//
//  AppButtons.swift
//  tun-ios
//
//  Created by AI Assistant
//

import SwiftUI

// MARK: - Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @State private var isPressed = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appFont(.body, weight: .medium))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.cornerRadius.medium)
                    .fill(
                        isEnabled ? 
                        Color.appPrimary : 
                        Color.appNeutral300
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .shadow(
                color: isEnabled ? Color.appShadow.opacity(0.2) : Color.clear,
                radius: configuration.isPressed ? 2 : 4,
                x: 0,
                y: configuration.isPressed ? 1 : 2
            )
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appFont(.body, weight: .medium))
            .foregroundColor(isEnabled ? .appPrimary : .appNeutral400)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.cornerRadius.medium)
                    .stroke(
                        isEnabled ? Color.appPrimary : Color.appNeutral300,
                        lineWidth: 1.5
                    )
                    .background(
                        RoundedRectangle(cornerRadius: AppSpacing.cornerRadius.medium)
                            .fill(Color.appBackground)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct TertiaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appFont(.body, weight: .medium))
            .foregroundColor(isEnabled ? .appPrimary : .appNeutral400)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.cornerRadius.medium)
                    .fill(
                        configuration.isPressed ? 
                        Color.appNeutral100 : 
                        Color.clear
                    )
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct AppDestructiveButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appFont(.body, weight: .medium))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.cornerRadius.medium)
                    .fill(
                        isEnabled ? 
                        Color.appError : 
                        Color.appNeutral300
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .shadow(
                color: isEnabled ? Color.appError.opacity(0.3) : Color.clear,
                radius: configuration.isPressed ? 2 : 4,
                x: 0,
                y: configuration.isPressed ? 1 : 2
            )
    }
}

struct FloatingActionButtonStyle: ButtonStyle {
    let size: CGFloat
    
    init(size: CGFloat = 56) {
        self.size = size
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appFont(.title3, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.appPrimary, Color.appSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
            .shadow(
                color: Color.appShadow.opacity(0.3),
                radius: configuration.isPressed ? 4 : 8,
                x: 0,
                y: configuration.isPressed ? 2 : 4
            )
    }
}

// MARK: - Icon Button Styles
struct IconButtonStyle: ButtonStyle {
    let size: CGFloat
    let backgroundColor: Color
    
    init(size: CGFloat = 44, backgroundColor: Color = .appNeutral100) {
        self.size = size
        self.backgroundColor = backgroundColor
    }
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.appFont(.body, weight: .medium))
            .foregroundColor(.appNeutral700)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.cornerRadius.small)
                    .fill(backgroundColor)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Button Extensions
extension Button {
    func primaryStyle() -> some View {
        self.buttonStyle(PrimaryButtonStyle())
    }
    
    func secondaryStyle() -> some View {
        self.buttonStyle(SecondaryButtonStyle())
    }
    
    func tertiaryStyle() -> some View {
        self.buttonStyle(TertiaryButtonStyle())
    }
    
    func destructiveStyle() -> some View {
        self.buttonStyle(AppDestructiveButtonStyle())
    }
    
    func floatingActionStyle(size: CGFloat = 56) -> some View {
        self.buttonStyle(FloatingActionButtonStyle(size: size))
    }
    
    func iconStyle(size: CGFloat = 44, backgroundColor: Color = .appNeutral100) -> some View {
        self.buttonStyle(IconButtonStyle(size: size, backgroundColor: backgroundColor))
    }
}

// MARK: - Preview
struct AppButtons_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: AppSpacing.medium) {
            Button("Primary Button") {}
                .primaryStyle()
            
            Button("Secondary Button") {}
                .secondaryStyle()
            
            Button("Tertiary Button") {}
                .tertiaryStyle()
            
            Button("Destructive Button") {}
                .destructiveStyle()
            
            HStack(spacing: AppSpacing.medium) {
                Button(action: {}) {
                    Image(systemName: "plus")
                }
                .floatingActionStyle()
                
                Button(action: {}) {
                    Image(systemName: "heart")
                }
                .iconStyle()
                
                Button(action: {}) {
                    Image(systemName: "star")
                }
                .iconStyle(backgroundColor: .appAccent.opacity(0.1))
            }
        }
        .padding(AppSpacing.large)
        .background(Color.appBackground)
    }
}