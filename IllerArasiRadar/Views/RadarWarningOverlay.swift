import SwiftUI

struct RadarWarningOverlay: View {
    let alert: RadarAlert
    let currentSpeed: Int
    
    var isOverSpeed: Bool {
        alert.speedLimit > 0 && currentSpeed > alert.speedLimit
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                // Hız limiti — trafik levhası stili
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: 46, height: 46)
                        .overlay(Circle().stroke(AppTheme.danger, lineWidth: 3.5))
                        .shadow(color: AppTheme.danger.opacity(0.2), radius: 4)
                    
                    Text("\(alert.speedLimit > 0 ? alert.speedLimit : 120)")
                        .font(.system(size: 17, weight: .black, design: .monospaced))
                }
                
                VStack(alignment: .leading, spacing: 2) {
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
                        .font(.system(size: 22, weight: .black, design: .monospaced))
                        .foregroundStyle(isOverSpeed ? AppTheme.danger : .primary)
                    Text("km/h")
                        .font(.system(size: 7, weight: .bold))
                        .foregroundStyle(.secondary)
                }
                .frame(width: 50, height: 50)
                .background(isOverSpeed ? AppTheme.danger.opacity(0.08) : Color.clear)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isOverSpeed ? AppTheme.danger.opacity(0.3) : .white.opacity(0.3), lineWidth: 0.5)
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            
            if isOverSpeed {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [AppTheme.danger, AppTheme.danger.opacity(0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 2)
            }
        }
        .glassCard(cornerRadius: 14, opacity: isOverSpeed ? 0.05 : 0.1)
    }
    
    private var distanceColor: Color {
        if alert.distance <= 800 { return AppTheme.danger }
        if alert.distance <= 1500 { return AppTheme.warning }
        return AppTheme.navyLight
    }
}
