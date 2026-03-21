import SwiftUI

// MARK: - Glassmorphism Modifiers

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 16
    var opacity: Double = 0.12
    
    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    // Blur arka plan
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThinMaterial)
                    
                    // Beyaz gradient overlay — cam hissi
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [
                                    .white.opacity(opacity + 0.08),
                                    .white.opacity(opacity)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                // Parlak ince border
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.6),
                                .white.opacity(0.15)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 6)
    }
}

struct GlassButton: ViewModifier {
    var isActive: Bool = true
    
    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(.ultraThinMaterial)
                    
                    RoundedRectangle(cornerRadius: 14)
                        .fill(
                            isActive
                                ? LinearGradient(
                                    colors: [
                                        Color(red: 0.1, green: 0.25, blue: 0.6).opacity(0.85),
                                        Color(red: 0.05, green: 0.15, blue: 0.4).opacity(0.95)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [Color.gray.opacity(0.25), Color.gray.opacity(0.15)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.35), .white.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.6
                    )
            )
            .shadow(
                color: isActive ? Color(red: 0.1, green: 0.25, blue: 0.6).opacity(0.3) : .clear,
                radius: 10, x: 0, y: 5
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 16, opacity: Double = 0.12) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, opacity: opacity))
    }
    
    func glassButton(isActive: Bool = true) -> some View {
        modifier(GlassButton(isActive: isActive))
    }
}

// MARK: - Theme Colors
enum AppTheme {
    static let navy = Color(red: 0.08, green: 0.18, blue: 0.42)
    static let navyLight = Color(red: 0.1, green: 0.25, blue: 0.55)
    static let accent = Color(red: 0.2, green: 0.5, blue: 0.9)
    static let success = Color(red: 0.18, green: 0.58, blue: 0.35)
    static let danger = Color(red: 0.85, green: 0.2, blue: 0.2)
    static let warning = Color(red: 0.9, green: 0.55, blue: 0.1)
    
    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.92, green: 0.94, blue: 0.97),
            Color(red: 0.88, green: 0.91, blue: 0.96),
            Color(red: 0.85, green: 0.89, blue: 0.95)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Haptic
enum HapticManager {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
}
