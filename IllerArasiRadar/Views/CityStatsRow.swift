import SwiftUI

struct CityStatsRow: View {
    let city: CityStats
    
    var body: some View {
        HStack(spacing: 8) {
            // Gradient accent bar
            RoundedRectangle(cornerRadius: 2)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.navyLight, AppTheme.accent],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 2.5, height: 22)
            
            Text(city.City)
                .font(.system(size: 13, weight: .medium))
            
            Spacer()
            
            if city.Radarli > 0 {
                HStack(spacing: 3) {
                    Circle().fill(AppTheme.danger).frame(width: 4, height: 4)
                    Text("\(city.Radarli)")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
            
            if city.Radarsiz > 0 {
                HStack(spacing: 3) {
                    Circle().fill(AppTheme.warning).frame(width: 4, height: 4)
                    Text("\(city.Radarsiz)")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
            }
            
            Text("\(city.total)")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .frame(width: 24, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}
