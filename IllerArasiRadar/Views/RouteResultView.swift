import SwiftUI

struct RouteResultView: View {
    let routeData: RouteData
    @EnvironmentObject var viewModel: RouteViewModel
    @EnvironmentObject var favoritesManager: FavoritesManager
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var storeManager: StoreManager

    @State private var showShareSheet = false
    @State private var isNavigating = false
    @State private var showAlternativeRoutes = false
    @State private var showDrivingMode = false

    var body: some View {
        VStack(spacing: 14) {
            routeHeader
            navigationButton

            if locationManager.showRadarWarning, let alert = locationManager.nearestRadar {
                RadarWarningOverlay(alert: alert, currentSpeed: locationManager.currentSpeedKmh)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            if isNavigating {
                HStack {
                    Spacer()
                    CommunityReportButton(routeId: routeData.id)
                        .environmentObject(locationManager)
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }

            RiskScoreBadge(score: routeData.riskScore)
                .transition(.move(edge: .top).combined(with: .opacity))

            statsRow
            totalBar
            detailSection

            if !routeData.Radars.filter(\.isActive).isEmpty { radarSection }
            if !routeData.SpeedTunnels.filter(\.isActive).isEmpty { tunnelSection }
        }
        .sheet(isPresented: $showShareSheet) { ShareSheet(text: shareText) }
        .sheet(isPresented: $showAlternativeRoutes) {
            AlternativeRoutesView()
                .environmentObject(viewModel)
                .environmentObject(storeManager)
        }
        .fullScreenCover(isPresented: $showDrivingMode) {
            DrivingModeView(routeData: routeData, isNavigating: $isNavigating)
                .environmentObject(locationManager)
        }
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
                    .font(.system(size: 15))
                    .foregroundStyle(isFavorite ? AppTheme.navyLight : .secondary.opacity(0.5))
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 0.5))
            }

            Button { showAlternativeRoutes = true } label: {
                Image(systemName: "arrow.triangle.branch")
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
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
        HStack(spacing: 10) {
            Button {
                if isNavigating {
                    locationManager.stopTracking()
                    isNavigating = false
                } else {
                    locationManager.startTracking(
                        radars: routeData.Radars,
                        tunnels: routeData.SpeedTunnels,
                        routeData: routeData
                    )
                    CarPlayManager.shared.setRouteSummary(from: routeData)
                    WatchBridge.shared.setRoute(
                        from: routeData.FromDistrict,
                        to: routeData.ToDistrict,
                        radarCount: routeData.RadarCount,
                        riskLevel: routeData.riskScore.level.label
                    )
                    isNavigating = true
                }
                HapticManager.impact(.medium)
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: isNavigating ? "stop.fill" : "location.north.fill")
                        .font(.system(size: 12, weight: .bold))
                    Text(isNavigating ? "Navigasyonu Durdur" : "Navigasyonu Başlat")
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
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.18), lineWidth: 0.5))
                .shadow(color: (isNavigating ? Color.red : AppTheme.navyLight).opacity(0.25), radius: 8, y: 4)
            }

            // Sürüş modu butonu (navigasyon aktifken)
            if isNavigating {
                Button {
                    showDrivingMode = true
                    HapticManager.impact(.light)
                } label: {
                    Image(systemName: "car.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 46, height: 46)
                        .background {
                            RoundedRectangle(cornerRadius: 14)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.navyLight, AppTheme.accent],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.white.opacity(0.18), lineWidth: 0.5))
                        .shadow(color: AppTheme.navyLight.opacity(0.3), radius: 8, y: 4)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isNavigating)
    }

    // MARK: - Stats
    private var statsRow: some View {
        HStack(spacing: 10) {
            statCard("Radar", routeData.RadarCount, AppTheme.danger, "video.fill")
            statCard("Kontrol N.", routeData.ControlPointCount, AppTheme.warning, "checkmark.shield.fill")
            statCard("Hız Koridoru", routeData.CorridorCount, AppTheme.navyLight, "speedometer")
        }
    }

    private func statCard(_ title: String, _ count: Int, _ color: Color, _ icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(color.opacity(0.7))
            Text("\(count)")
                .font(.system(size: 24, weight: .black, design: .monospaced))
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
            Circle().fill(AppTheme.warning).frame(width: 5, height: 5)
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
                HStack(spacing: 10) {
                    ZStack {
                        Circle().fill(AppTheme.danger.opacity(0.1)).frame(width: 28, height: 28)
                        Image(systemName: "video.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AppTheme.danger)
                    }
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
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(AppTheme.danger.opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
            }
        }
        .glassCard()
    }

    // MARK: - Tunnel
    private var tunnelSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader("Hız Koridorları", count: routeData.SpeedTunnels.filter(\.isActive).count)
            ForEach(routeData.SpeedTunnels.filter(\.isActive)) { t in
                HStack(spacing: 10) {
                    ZStack {
                        Circle().fill(AppTheme.navyLight.opacity(0.1)).frame(width: 28, height: 28)
                        Image(systemName: "speedometer")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AppTheme.navyLight)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(t.name ?? "Hız Koridoru").font(.system(size: 12, weight: .medium)).lineLimit(2)
                        HStack(spacing: 8) {
                            if let l = t.length { Text("\(l) km").font(.system(size: 10)).foregroundStyle(.tertiary) }
                            if let s = t.speedLimit { Text("\(s) km/h").font(.system(size: 10)).foregroundStyle(.tertiary) }
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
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

// MARK: - Tam Ekran Sürüş Modu

struct DrivingModeView: View {
    let routeData: RouteData
    @Binding var isNavigating: Bool

    @EnvironmentObject var locationManager: LocationManager
    @Environment(\.dismiss) var dismiss

    @State private var pulseScale: CGFloat = 1.0

    var body: some View {
        ZStack {
            AppTheme.drivingBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Üst bar — rota özeti
                routeSummaryBar
                    .padding(.top, 60)
                    .padding(.horizontal, 20)

                Spacer()

                // Orta — hız göstergesi
                speedGauge
                    .padding(.horizontal, 40)

                Spacer()

                // Alt — radar uyarısı veya "temiz yol"
                radarWarningSection
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)

                // Durdur + Kapat butonları
                actionButtons
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    // MARK: - Rota özeti
    private var routeSummaryBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(routeData.FromDistrict)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.6))
                HStack(spacing: 4) {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .black))
                        .foregroundStyle(AppTheme.accent)
                    Text(routeData.ToDistrict)
                        .font(.system(size: 15, weight: .black))
                        .foregroundStyle(.white)
                }
            }

            Spacer()

            // Özet istatistikler
            HStack(spacing: 10) {
                miniStat(count: routeData.RadarCount, color: AppTheme.danger, icon: "video.fill")
                miniStat(count: routeData.ControlPointCount, color: AppTheme.warning, icon: "checkmark.shield.fill")
                miniStat(count: routeData.CorridorCount, color: AppTheme.navyLight, icon: "speedometer")
            }

            // Kapat (sürüş modundan çık, navigasyon devam eder)
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white.opacity(0.6))
                    .frame(width: 32, height: 32)
                    .background(.white.opacity(0.1))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(.white.opacity(0.15), lineWidth: 0.5))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .darkGlassCard(cornerRadius: 18)
    }

    private func miniStat(count: Int, color: Color, icon: String) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(color)
            Text("\(count)")
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundStyle(.white)
        }
    }

    // MARK: - Hız göstergesi
    private var speedGauge: some View {
        let isOver = locationManager.isOverSpeed
        let speed = locationManager.currentSpeedKmh

        return ZStack {
            // Dış halka — pulsing (hız aşımında)
            if isOver {
                Circle()
                    .stroke(AppTheme.danger.opacity(0.2), lineWidth: 2)
                    .frame(width: 220, height: 220)
                    .scaleEffect(pulseScale)
                    .animation(
                        .easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                        value: pulseScale
                    )
                    .onAppear { pulseScale = 1.12 }
                    .onDisappear { pulseScale = 1.0 }
            }

            // Ana çember
            Circle()
                .fill(.white.opacity(isOver ? 0.04 : 0.03))
                .frame(width: 200, height: 200)
                .overlay(
                    Circle()
                        .stroke(
                            isOver ? AppTheme.danger.opacity(0.6) : .white.opacity(0.12),
                            lineWidth: isOver ? 2 : 1
                        )
                )

            // İç içerik
            VStack(spacing: 4) {
                Text("\(speed)")
                    .font(.system(size: 72, weight: .black, design: .monospaced))
                    .foregroundStyle(isOver ? AppTheme.danger : .white)
                    .monospacedDigit()

                Text("km/h")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white.opacity(0.5))

                if isOver {
                    Text("HIZ AŞILDI")
                        .font(.system(size: 11, weight: .black))
                        .foregroundStyle(AppTheme.danger)
                        .kerning(1.5)
                        .padding(.top, 4)
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isOver)
    }

    // MARK: - Radar uyarısı
    private var radarWarningSection: some View {
        Group {
            if locationManager.showRadarWarning, let alert = locationManager.nearestRadar {
                drivingModeRadarCard(alert: alert)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                clearRoadCard
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: locationManager.showRadarWarning)
    }

    private func drivingModeRadarCard(alert: RadarAlert) -> some View {
        let isOver = alert.speedLimit > 0 && locationManager.currentSpeedKmh > alert.speedLimit

        return HStack(spacing: 16) {
            // Trafik levhası
            ZStack {
                Circle().fill(.white).frame(width: 60, height: 60)
                    .overlay(Circle().stroke(AppTheme.danger, lineWidth: 4))
                    .shadow(color: AppTheme.danger.opacity(isOver ? 0.5 : 0.2), radius: isOver ? 12 : 6)
                Text("\(alert.speedLimit > 0 ? alert.speedLimit : 120)")
                    .font(.system(size: 22, weight: .black, design: .monospaced))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(alert.type == .radar ? "⚠️ Radar Noktası" : "⚠️ Hız Koridoru")
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(isOver ? AppTheme.danger : .white)
                Text(alert.name)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }

            Spacer()

            Text(alert.distanceText)
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundStyle(distanceColor(alert.distance))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .darkGlassCard(cornerRadius: 18)
        .overlay(
            isOver
                ? RoundedRectangle(cornerRadius: 18).stroke(AppTheme.danger.opacity(0.5), lineWidth: 1.5)
                : nil
        )
    }

    private var clearRoadCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 22))
                .foregroundStyle(AppTheme.success)
            VStack(alignment: .leading, spacing: 2) {
                Text("Temiz Yol")
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(.white)
                Text("Yakında radar noktası bulunmuyor")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.45))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .darkGlassCard(cornerRadius: 18)
    }

    private func distanceColor(_ distance: Double) -> Color {
        if distance <= 800 { return AppTheme.danger }
        if distance <= 1500 { return AppTheme.warning }
        return AppTheme.success
    }

    // MARK: - Aksiyon butonları
    private var actionButtons: some View {
        Button {
            locationManager.stopTracking()
            isNavigating = false
            HapticManager.impact(.medium)
            dismiss()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "stop.fill").font(.system(size: 12, weight: .bold))
                Text("Navigasyonu Durdur").font(.system(size: 14, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [.red.opacity(0.8), .red.opacity(0.65)], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.15), lineWidth: 0.5))
            .shadow(color: .red.opacity(0.3), radius: 10, y: 4)
        }
    }
}

// MARK: - ShareSheet

struct ShareSheet: UIViewControllerRepresentable {
    let text: String
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [text], applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
}
