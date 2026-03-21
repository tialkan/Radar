import SwiftUI
import MapKit

/// Ana ekrandaki mini harita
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
                        .stroke(Color(red: 0.1, green: 0.25, blue: 0.55), lineWidth: 3)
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
    
    var body: some View {
        ZStack {
            Map(position: $cameraPosition) {
                UserAnnotation()
                
                if let data = viewModel.routeData {
                    if !data.Coordinates.isEmpty {
                        MapPolyline(coordinates: data.routeCoordinates)
                            .stroke(Color(red: 0.1, green: 0.25, blue: 0.55), lineWidth: 4)
                    }
                    
                    ForEach(data.SpeedTunnels.filter(\.isActive)) { tunnel in
                        if let coords = tunnel.coordinates, !coords.isEmpty {
                            MapPolyline(coordinates: coords.map(\.clCoordinate))
                                .stroke(.red, style: StrokeStyle(lineWidth: 4, dash: [10, 6]))
                        }
                        Annotation("", coordinate: tunnel.startCoordinate) { tunnelPin }
                        Annotation("", coordinate: tunnel.endCoordinate) { tunnelPin }
                    }
                    
                    ForEach(data.Radars.filter(\.isActive)) { radar in
                        Annotation("", coordinate: radar.coordinate) { radarPin(radar) }
                    }
                }
            }
            .mapStyle(.standard(elevation: .realistic))
            .mapControls {
                MapUserLocationButton()
                MapCompass()
                MapScaleView()
            }
            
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
    }
    
    private func radarPin(_ radar: Radar) -> some View {
        VStack(spacing: 1) {
            ZStack {
                Circle().fill(.red).frame(width: 22, height: 22)
                Image(systemName: "video.fill")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.white)
            }
            if let limit = radar.speedLimit {
                Text("\(limit)")
                    .font(.system(size: 7, weight: .bold, design: .monospaced))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 2).padding(.vertical, 1)
                    .background(.red).clipShape(Capsule())
            }
        }
    }
    
    private var tunnelPin: some View {
        ZStack {
            Circle().fill(Color(red: 0.1, green: 0.25, blue: 0.55)).frame(width: 16, height: 16)
            Image(systemName: "speedometer")
                .font(.system(size: 7, weight: .bold)).foregroundStyle(.white)
        }
    }
    
    private var legendView: some View {
        VStack(alignment: .leading, spacing: 3) {
            legendRow(.blue, "Rota", isDashed: false)
            legendRow(.red, "Hız Koridoru", isDashed: true)
            HStack(spacing: 4) {
                Circle().fill(.red).frame(width: 5, height: 5)
                Text("Radar").font(.system(size: 9))
            }
        }
        .padding(8)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
    
    private func legendRow(_ color: Color, _ label: String, isDashed: Bool) -> some View {
        HStack(spacing: 4) {
            if isDashed {
                HStack(spacing: 2) {
                    ForEach(0..<3, id: \.self) { _ in
                        Rectangle().fill(color).frame(width: 4, height: 2)
                    }
                }.frame(width: 14)
            } else {
                Rectangle().fill(Color(red: 0.1, green: 0.25, blue: 0.55)).frame(width: 14, height: 2)
            }
            Text(label).font(.system(size: 9))
        }
    }
    
    private var speedBadge: some View {
        VStack(spacing: 1) {
            Text("\(locationManager.currentSpeedKmh)")
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .foregroundStyle(locationManager.isOverSpeed ? .red : .primary)
            Text("km/h").font(.system(size: 8, weight: .medium)).foregroundStyle(.secondary)
        }
        .frame(width: 52, height: 52)
        .background(.ultraThinMaterial)
        .clipShape(Circle())
        .overlay(Circle().stroke(locationManager.isOverSpeed ? .red : .gray.opacity(0.2), lineWidth: 1.5))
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
