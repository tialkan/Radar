import SwiftUI

struct RouteResultView: View {
    let routeData: RouteData
    @EnvironmentObject var viewModel: RouteViewModel
    @EnvironmentObject var favoritesManager: FavoritesManager
    @EnvironmentObject var locationManager: LocationManager
    
    @State private var showShareSheet = false
    @State private var isNavigating = false
    
    var body: some View {
        VStack(spacing: 14) {
            routeHeader
            navigationButton
            
            if locationManager.showRadarWarning, let alert = locationManager.nearestRadar {
                RadarWarningOverlay(alert: alert, currentSpeed: locationManager.currentSpeedKmh)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            statsRow
            totalBar
            detailSection
            
            if !routeData.Radars.filter(\.isActive).isEmpty { radarSection }
            if !routeData.SpeedTunnels.filter(\.isActive).isEmpty { tunnelSection }
        }
        .sheet(isPresented: $showShareSheet) { ShareSheet(text: shareText) }
        .animation(.easeInOut(duration: 0.3), value: locationManager.showRadarWarning)
    }
    
    // MARK: - Header
    private var routeHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(routeData.FromDistrict)
                    .font(.system(size: 14, weight: .semibold))
                HStack(spacing: 5) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 9, weight: .black))
                        .foregroundStyle(AppTheme.accent)
                    Text(routeData.ToDistrict)
                        .font(.system(size: 14, weight: .semibold))
                }
            }
            Spacer()
            
            Button { toggleFavorite() } label: {
                Image(systemName: isFavorite ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 16))
                    .foregroundStyle(isFavorite ? AppTheme.navyLight : Color.gray.opacity(0.35))
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 0.5))
            }
            
            Button { showShareSheet = true } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 0.5))
            }
        }
        .padding(16)
        .glassCard()
    }
    
    // MARK: - Navigation
    private var navigationButton: some View {
        Button {
            if isNavigating {
                locationManager.stopTracking()
            } else {
                locationManager.startTracking(radars: routeData.Radars, tunnels: routeData.SpeedTunnels)
            }
            isNavigating.toggle()
            HapticManager.impact(.medium)
        } label: {
            HStack(spacing: 7) {
                Image(systemName: isNavigating ? "stop.fill" : "location.north.fill")
                    .font(.system(size: 12, weight: .bold))
                Text(isNavigating ? "Navigasyonu Durdur" : "Radar Navigasyonunu Başlat")
                    .font(.system(size: 13, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        isNavigating
                            ? LinearGradient(colors: [.red.opacity(0.85), .red.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            : LinearGradient(colors: [AppTheme.navy, AppTheme.navyLight], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(0.2), lineWidth: 0.5)
            )
            .shadow(color: (isNavigating ? Color.red : AppTheme.navyLight).opacity(0.25), radius: 8, y: 4)
        }
    }
    
    // MARK: - Stats
    private var statsRow: some View {
        HStack(spacing: 10) {
            statCard("Radar", routeData.RadarCount, AppTheme.danger)
            statCard("Kontrol N.", routeData.ControlPointCount, AppTheme.warning)
            statCard("Hız Koridoru", routeData.CorridorCount, AppTheme.navyLight)
        }
    }
    
    private func statCard(_ title: String, _ count: Int, _ color: Color) -> some View {
        VStack(spacing: 5) {
            Text("\(count)")
                .font(.system(size: 22, weight: .black, design: .monospaced))
                .foregroundStyle(color)
            Text(title)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassCard(cornerRadius: 14, opacity: 0.1)
    }
    
    // MARK: - Total
    private var totalBar: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(AppTheme.warning)
                .frame(width: 5, height: 5)
            Text("Toplam \(routeData.totalCheckpoints) kontrol noktası")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, 4)
    }
    
    // MARK: - Detail
    private var detailSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Güzergah Detayı")
            ForEach(routeData.Cities.filter(\.hasData)) { city in
                CityStatsRow(city: city)
                if city.id != routeData.Cities.filter(\.hasData).last?.id {
                    Divider().padding(.horizontal, 16).opacity(0.4)
                }
            }
        }
        .glassCard()
    }
    
    // MARK: - Radar
    private var radarSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Radar Noktaları", count: routeData.Radars.filter(\.isActive).count)
            ForEach(routeData.Radars.filter(\.isActive)) { radar in
                HStack(spacing: 8) {
                    Circle().fill(AppTheme.danger).frame(width: 5, height: 5)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(radar.provinceName ?? "—").font(.system(size: 12, weight: .medium))
                        if let d = radar.districtName {
                            Text(d).font(.system(size: 10)).foregroundStyle(.tertiary)
                        }
                    }
                    Spacer()
                    if let limit = radar.speedLimit {
                        Text("\(limit) km/h")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(AppTheme.danger)
                            .padding(.horizontal, 7).padding(.vertical, 3)
                            .background(AppTheme.danger.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 8)
            }
        }
        .glassCard()
    }
    
    // MARK: - Tunnel
    private var tunnelSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Hız Koridorları", count: routeData.SpeedTunnels.filter(\.isActive).count)
            ForEach(routeData.SpeedTunnels.filter(\.isActive)) { t in
                HStack(spacing: 8) {
                    Circle().fill(AppTheme.navyLight).frame(width: 5, height: 5)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(t.name ?? "Hız Koridoru").font(.system(size: 12, weight: .medium)).lineLimit(2)
                        HStack(spacing: 8) {
                            if let l = t.length {
                                Text("\(l) km").font(.system(size: 10)).foregroundStyle(.tertiary)
                            }
                            if let s = t.speedLimit {
                                Text("\(s) km/h").font(.system(size: 10)).foregroundStyle(.tertiary)
                            }
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.vertical, 8)
            }
        }
        .glassCard()
    }
    
    // MARK: - Helpers
    private func sectionHeader(_ title: String, count: Int? = nil) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.secondary)
                .kerning(0.5)
            Spacer()
            if let c = count {
                Text("\(c)")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(.quaternary)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
    }
    
    private var isFavorite: Bool {
        guard let fd = viewModel.fromDistrict, let td = viewModel.toDistrict else { return false }
        return favoritesManager.isFavorite(fromDistrictId: fd.Id, toDistrictId: td.Id)
    }
    
    private func toggleFavorite() {
        guard let fc = viewModel.fromCity, let fd = viewModel.fromDistrict,
              let tc = viewModel.toCity, let td = viewModel.toDistrict else { return }
        HapticManager.impact(.light)
        if isFavorite {
            if let fav = favoritesManager.favorites.first(where: { $0.fromDistrictId == fd.Id && $0.toDistrictId == td.Id }) {
                favoritesManager.removeFavorite(fav)
            }
        } else {
            favoritesManager.addFavorite(fromCity: fc, fromDistrict: fd, toCity: tc, toDistrict: td)
        }
    }
    
    private var shareText: String {
        var t = "Iller Arasi Radar\n\n\(routeData.FromDistrict) > \(routeData.ToDistrict)\n\n"
        t += "Radar: \(routeData.RadarCount)\nKontrol Noktasi: \(routeData.ControlPointCount)\nHiz Koridoru: \(routeData.CorridorCount)\n\n"
        for c in routeData.Cities.filter(\.hasData) {
            var p = [String]()
            if c.Radarli > 0 { p.append("\(c.Radarli) radarli") }
            if c.Radarsiz > 0 { p.append("\(c.Radarsiz) radarsiz") }
            t += "\(c.City): \(p.joined(separator: ", "))\n"
        }
        return t + "\nToplam \(routeData.totalCheckpoints) kontrol noktasi."
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let text: String
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
