import SwiftUI

struct RadarWarningOverlay: View {
    let alert: RadarAlert
    let currentSpeed: Int

    var isOverSpeed: Bool {
        alert.speedLimit > 0 && currentSpeed > alert.speedLimit
    }

    var body: some View {
        HStack(spacing: 14) {
            // Trafik levhası stili hız limiti
            ZStack {
                // Dış gölge halkası
                Circle()
                    .fill(AppTheme.danger.opacity(isOverSpeed ? 0.18 : 0.08))
                    .frame(width: 56, height: 56)

                Circle()
                    .fill(.white)
                    .frame(width: 48, height: 48)
                    .overlay(
                        Circle().stroke(AppTheme.danger, lineWidth: isOverSpeed ? 4 : 3.5)
                    )
                    .shadow(color: AppTheme.danger.opacity(isOverSpeed ? 0.35 : 0.15), radius: isOverSpeed ? 8 : 4)

                Text("\(alert.speedLimit > 0 ? alert.speedLimit : 120)")
                    .font(.system(size: 17, weight: .black, design: .monospaced))
                    .foregroundStyle(.black)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(alert.type == .radar ? "Radar Noktası" : "Hız Koridoru")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(isOverSpeed ? AppTheme.danger : .primary)

                Text(alert.name)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(alert.distanceText)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(distanceColor)
            }

            Spacer()

            // Mevcut hız
            VStack(spacing: 1) {
                Text("\(currentSpeed)")
                    .font(.system(size: 24, weight: .black, design: .monospaced))
                    .foregroundStyle(isOverSpeed ? AppTheme.danger : .primary)
                    .monospacedDigit()
                Text("km/h")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 52, height: 52)
            .background(isOverSpeed ? AppTheme.danger.opacity(0.08) : Color.clear)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isOverSpeed ? AppTheme.danger.opacity(0.4) : .white.opacity(0.25),
                        lineWidth: isOverSpeed ? 1 : 0.5
                    )
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .glassCard(cornerRadius: 16, opacity: isOverSpeed ? 0.04 : 0.10)
        .overlay(
            // Hız aşımı kırmızı border
            isOverSpeed
                ? RoundedRectangle(cornerRadius: 16)
                    .stroke(AppTheme.danger.opacity(0.4), lineWidth: 1)
                : nil
        )
        // Alt kırmızı çizgi (hız aşımı göstergesi)
        .overlay(alignment: .bottom) {
            if isOverSpeed {
                RoundedRectangle(cornerRadius: 2)
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.danger, AppTheme.danger.opacity(0.4)],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(height: 2.5)
                    .padding(.horizontal, 16)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isOverSpeed)
    }

    private var distanceColor: Color {
        if alert.distance <= 800 { return AppTheme.danger }
        if alert.distance <= 1500 { return AppTheme.warning }
        return AppTheme.navyLight
    }
}
