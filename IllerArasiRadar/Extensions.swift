import SwiftUI

// MARK: - Glassmorphism Modifiers

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 16
    var opacity: Double = 0.12
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.regularMaterial)

                    // Specular highlight — cam yüzeyi ışık yansıması
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: colorScheme == .dark
                                    ? [.white.opacity(0.06), .clear, .white.opacity(0.02)]
                                    : [.white.opacity(0.70), .white.opacity(0.28), .white.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: colorScheme == .dark
                                ? [.white.opacity(0.16), .white.opacity(0.04)]
                                : [.white.opacity(0.72), .white.opacity(0.16)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.7
                    )
            )
            .shadow(
                color: colorScheme == .dark ? .black.opacity(0.28) : .black.opacity(0.07),
                radius: 14, x: 0, y: 6
            )
    }
}

/// Öne çıkan, koyu-arka planlı cam kart (sürüş modu, uyarı overlay)
struct DarkGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.ultraThickMaterial)
                        .environment(\.colorScheme, .dark)

                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.08), .clear, .white.opacity(0.03)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.2), .white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.7
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 8)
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
                                        Color(red: 0.12, green: 0.28, blue: 0.65).opacity(0.88),
                                        Color(red: 0.06, green: 0.16, blue: 0.44).opacity(0.96)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                : LinearGradient(
                                    colors: [Color.gray.opacity(0.22), Color.gray.opacity(0.12)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                        )

                    // Üst parlaklık katmanı
                    if isActive {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.18), .clear],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(isActive ? 0.38 : 0.12), .white.opacity(isActive ? 0.08 : 0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.6
                    )
            )
            .shadow(
                color: isActive ? Color(red: 0.12, green: 0.28, blue: 0.65).opacity(0.32) : .clear,
                radius: 12, x: 0, y: 5
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 16, opacity: Double = 0.12) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, opacity: opacity))
    }

    func darkGlassCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(DarkGlassCard(cornerRadius: cornerRadius))
    }

    func glassButton(isActive: Bool = true) -> some View {
        modifier(GlassButton(isActive: isActive))
    }
}

// MARK: - Theme Colors
enum AppTheme {
    static let navy      = Color(red: 0.08, green: 0.18, blue: 0.42)
    static let navyLight = Color(red: 0.12, green: 0.28, blue: 0.58)
    static let accent    = Color(red: 0.22, green: 0.52, blue: 0.92)
    static let success   = Color(red: 0.16, green: 0.62, blue: 0.36)
    static let danger    = Color(red: 0.88, green: 0.18, blue: 0.18)
    static let warning   = Color(red: 0.94, green: 0.56, blue: 0.08)

    static let backgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.94, green: 0.95, blue: 0.98),
            Color(red: 0.90, green: 0.92, blue: 0.97),
            Color(red: 0.87, green: 0.90, blue: 0.96)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let darkBackgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.07, green: 0.08, blue: 0.13),
            Color(red: 0.05, green: 0.07, blue: 0.12),
            Color(red: 0.04, green: 0.06, blue: 0.10)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static func dynamicBackground(for colorScheme: ColorScheme) -> LinearGradient {
        colorScheme == .dark ? darkBackgroundGradient : backgroundGradient
    }

    /// Sürüş modu — her zaman koyu
    static let drivingBackground = LinearGradient(
        colors: [
            Color(red: 0.05, green: 0.06, blue: 0.10),
            Color(red: 0.03, green: 0.04, blue: 0.08)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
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
