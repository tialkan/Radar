import SwiftUI
import MapKit

// MARK: - Mini Harita (Ana Ekran)

struct LiveMapView: View {
    @EnvironmentObject var viewModel: RouteViewModel

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.0, longitude: 35.0),
            span: MKCoordinateSpan(latitudeDelta: 8, longitudeDelta: 12)
        )
    )

    var body: some View {
        Map(position: $cameraPosition) {
            UserAnnotation()

            if let data = viewModel.routeData {
                if !data.Coordinates.isEmpty {
                    MapPolyline(coordinates: data.routeCoordinates)
                        .stroke(AppTheme.navyLight, lineWidth: 3)
                }

                ForEach(data.SpeedTunnels.filter(\.isActive)) { tunnel in
                    if let coords = tunnel.coordinates, !coords.isEmpty {
                        MapPolyline(coordinates: coords.map(\.clCoordinate))
                            .stroke(.red, style: StrokeStyle(lineWidth: 3, dash: [8, 5]))
                    }
                    Annotation("", coordinate: tunnel.startCoordinate) {
                        Circle().fill(.red).frame(width: 6, height: 6)
                    }
                }
            }
        }
        .mapStyle(.standard(elevation: .flat))
        .mapControls { }
        .allowsHitTesting(false)
        .onChange(of: viewModel.routeData) { _, newData in
            guard let data = newData, !data.Coordinates.isEmpty else { return }
            fitToRoute(data)
        }
    }

    private func fitToRoute(_ data: RouteData) {
        let coords = data.routeCoordinates
        let lats = coords.map(\.latitude)
        let lons = coords.map(\.longitude)
        withAnimation(.easeInOut(duration: 0.6)) {
            cameraPosition = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: (lats.min()! + lats.max()!) / 2,
                    longitude: (lons.min()! + lons.max()!) / 2
                ),
                span: MKCoordinateSpan(
                    latitudeDelta: (lats.max()! - lats.min()!) * 1.5,
                    longitudeDelta: (lons.max()! - lons.min()!) * 1.5
                )
            ))
        }
    }
}

// MARK: - Tam Ekran Harita

struct FullMapView: View {
    @EnvironmentObject var viewModel: RouteViewModel
    @EnvironmentObject var locationManager: LocationManager

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 39.0, longitude: 35.0),
            span: MKCoordinateSpan(latitudeDelta: 8, longitudeDelta: 12)
        )
    )

    @State private var selectedRadar: Radar?
    @State private var selectedTunnel: SpeedTunnel?

    var body: some View {
        ZStack {
            Map(position: $cameraPosition) {
                UserAnnotation()

                if let data = viewModel.routeData {
                    if !data.Coordinates.isEmpty {
                        MapPolyline(coordinates: data.routeCoordinates)
                            .stroke(AppTheme.navyLight, lineWidth: 4)
                    }

                    ForEach(data.SpeedTunnels.filter(\.isActive)) { tunnel in
                        if let coords = tunnel.coordinates, !coords.isEmpty {
                            MapPolyline(coordinates: coords.map(\.clCoordinate))
                                .stroke(.red, style: StrokeStyle(lineWidth: 4, dash: [10, 6]))
                        }
                        Annotation("", coordinate: tunnel.startCoordinate) {
                            tunnelPinView(tunnel, isStart: true)
                        }
                        Annotation("", coordinate: tunnel.endCoordinate) {
                            tunnelPinView(tunnel, isStart: false)
                        }
                    }

                    ForEach(data.Radars.filter(\.isActive)) { radar in
                        Annotation("", coordinate: radar.coordinate) {
                            radarPinView(radar)
                        }
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapScaleView()
            }

            // Boş rota mesajı
            if viewModel.routeData == nil {
                VStack(spacing: 10) {
                    Image(systemName: "map")
                        .font(.system(size: 28))
                        .foregroundStyle(.secondary.opacity(0.4))
                    Text("Henüz rota oluşturulmadı")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                .padding(18)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            // Alt bar — lejant + hız
            VStack {
                Spacer()
                HStack(alignment: .bottom) {
                    legendView
                    Spacer()
                    if locationManager.isTracking { speedBadge }
                }
                .padding(12)
            }
        }
        .onAppear {
            guard let data = viewModel.routeData, !data.Coordinates.isEmpty else { return }
            fitToRoute(data)
        }
        .sheet(item: $selectedRadar) { radar in
            RadarDetailSheet(radar: radar)
                .presentationDetents([.height(280)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(24)
        }
        .sheet(item: $selectedTunnel) { tunnel in
            TunnelDetailSheet(tunnel: tunnel)
                .presentationDetents([.height(240)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(24)
        }
    }

    // MARK: - Radar Pin
    @ViewBuilder
    private func radarPinView(_ radar: Radar) -> some View {
        Button {
            HapticManager.impact(.light)
            selectedRadar = radar
        } label: {
            VStack(spacing: 2) {
                ZStack {
                    Circle()
                        .fill(AppTheme.danger.opacity(0.18))
                        .frame(width: 34, height: 34)
                    Circle()
                        .fill(AppTheme.danger)
                        .frame(width: 26, height: 26)
                        .overlay(Circle().stroke(.white.opacity(0.35), lineWidth: 1))
                    Image(systemName: "video.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                }
                if let limit = radar.speedLimit {
                    Text("\(limit)")
                        .font(.system(size: 8, weight: .black, design: .monospaced))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 4).padding(.vertical, 2)
                        .background(AppTheme.danger)
                        .clipShape(Capsule())
                        .shadow(color: AppTheme.danger.opacity(0.4), radius: 3)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tünel Pin
    @ViewBuilder
    private func tunnelPinView(_ tunnel: SpeedTunnel, isStart: Bool) -> some View {
        Button {
            HapticManager.impact(.light)
            selectedTunnel = tunnel
        } label: {
            ZStack {
                Circle()
                    .fill(AppTheme.navyLight.opacity(0.18))
                    .frame(width: 26, height: 26)
                Circle()
                    .fill(AppTheme.navyLight)
                    .frame(width: 18, height: 18)
                    .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 0.8))
                Image(systemName: isStart ? "arrow.right.to.line" : "arrow.left.to.line")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Lejant
    private var legendView: some View {
        VStack(alignment: .leading, spacing: 5) {
            legendRow(AppTheme.navyLight, "Güzergah", isDashed: false)
            legendRow(.red, "Hız Koridoru", isDashed: true)
            HStack(spacing: 5) {
                Circle().fill(AppTheme.danger).frame(width: 6, height: 6)
                Text("Radar").font(.system(size: 10))
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.25), lineWidth: 0.5))
    }

    private func legendRow(_ color: Color, _ label: String, isDashed: Bool) -> some View {
        HStack(spacing: 5) {
            if isDashed {
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { _ in Rectangle().fill(color).frame(width: 4, height: 2) }
                }.frame(width: 14)
            } else {
                Rectangle().fill(color).frame(width: 14, height: 2)
            }
            Text(label).font(.system(size: 10))
        }
    }

    // MARK: - Hız rozeti
    private var speedBadge: some View {
        VStack(spacing: 1) {
            Text("\(locationManager.currentSpeedKmh)")
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .foregroundStyle(locationManager.isOverSpeed ? AppTheme.danger : .primary)
            Text("km/h").font(.system(size: 8, weight: .medium)).foregroundStyle(.secondary)
        }
        .frame(width: 56, height: 56)
        .background(.ultraThinMaterial)
        .clipShape(Circle())
        .overlay(Circle().stroke(locationManager.isOverSpeed ? AppTheme.danger : .gray.opacity(0.2), lineWidth: 1.5))
        .shadow(color: locationManager.isOverSpeed ? AppTheme.danger.opacity(0.3) : .clear, radius: 8)
    }

    private func fitToRoute(_ data: RouteData) {
        let coords = data.routeCoordinates
        let lats = coords.map(\.latitude)
        let lons = coords.map(\.longitude)
        withAnimation(.easeInOut(duration: 0.8)) {
            cameraPosition = .region(MKCoordinateRegion(
                center: CLLocationCoordinate2D(
                    latitude: (lats.min()! + lats.max()!) / 2,
                    longitude: (lons.min()! + lons.max()!) / 2
                ),
                span: MKCoordinateSpan(
                    latitudeDelta: (lats.max()! - lats.min()!) * 1.4,
                    longitudeDelta: (lons.max()! - lons.min()!) * 1.4
                )
            ))
        }
    }
}

// MARK: - Radar Detay Sheet

struct RadarDetailSheet: View {
    let radar: Radar
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(.secondary.opacity(0.3))
                .frame(width: 36, height: 4)
                .padding(.top, 10)
                .padding(.bottom, 20)

            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(AppTheme.danger.opacity(0.1)).frame(width: 64, height: 64)
                    Circle().fill(AppTheme.danger.opacity(0.16)).frame(width: 48, height: 48)
                    Image(systemName: "video.fill")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(AppTheme.danger)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Radar Noktası")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.secondary)
                        .kerning(0.8)
                    Text(radar.provinceName ?? "Bilinmiyor")
                        .font(.system(size: 20, weight: .black))
                    if let district = radar.districtName {
                        Text(district)
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                if let limit = radar.speedLimit {
                    VStack(spacing: 3) {
                        ZStack {
                            Circle().fill(.white).frame(width: 56, height: 56)
                                .overlay(Circle().stroke(AppTheme.danger, lineWidth: 3.5))
                                .shadow(color: AppTheme.danger.opacity(0.2), radius: 6)
                            Text("\(limit)")
                                .font(.system(size: 19, weight: .black, design: .monospaced))
                        }
                        Text("km/h").font(.system(size: 9, weight: .bold)).foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.horizontal, 24)

            Divider().padding(.horizontal, 24).padding(.vertical, 18)

            VStack(spacing: 12) {
                if let direction = radar.direction, !direction.isEmpty {
                    detailRow(icon: "arrow.up.right.circle", label: "Yön", value: direction)
                }
                if let code = radar.code {
                    detailRow(icon: "number.circle", label: "Kod", value: code)
                }
                detailRow(
                    icon: "location.circle",
                    label: "Koordinat",
                    value: String(format: "%.4f°, %.4f°", radar.y, radar.x)
                )
            }
            .padding(.horizontal, 24)

            Spacer()
        }
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(AppTheme.accent)
                .frame(width: 22)
            Text(label).font(.system(size: 13)).foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Tünel Detay Sheet

struct TunnelDetailSheet: View {
    let tunnel: SpeedTunnel

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(.secondary.opacity(0.3))
                .frame(width: 36, height: 4)
                .padding(.top, 10)
                .padding(.bottom, 20)

            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(AppTheme.navyLight.opacity(0.1)).frame(width: 64, height: 64)
                    Circle().fill(AppTheme.navyLight.opacity(0.16)).frame(width: 48, height: 48)
                    Image(systemName: "speedometer")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(AppTheme.navyLight)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Hız Koridoru")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.secondary)
                        .kerning(0.8)
                    Text(tunnel.name ?? (tunnel.provinceName ?? "Bilinmiyor"))
                        .font(.system(size: 18, weight: .black))
                        .lineLimit(2)
                    if let district = tunnel.districtName {
                        Text(district).font(.system(size: 13)).foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 24)

            Divider().padding(.horizontal, 24).padding(.vertical, 16)

            HStack(spacing: 12) {
                if let length = tunnel.length {
                    infoChip(icon: "ruler", value: "\(length) km", label: "Uzunluk")
                }
                if let limit = tunnel.speedLimit {
                    infoChip(icon: "speedometer", value: "\(limit) km/h", label: "Hız Limiti")
                }
                if let direction = tunnel.direction, !direction.isEmpty {
                    infoChip(icon: "arrow.up.right", value: direction, label: "Yön")
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
    }

    private func infoChip(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(AppTheme.navyLight)
            Text(value).font(.system(size: 15, weight: .bold, design: .monospaced))
            Text(label).font(.system(size: 10)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .glassCard(cornerRadius: 12, opacity: 0.08)
    }
}
