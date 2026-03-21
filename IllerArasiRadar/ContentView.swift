import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: RouteViewModel
    @EnvironmentObject var favoritesManager: FavoritesManager
    @EnvironmentObject var locationManager: LocationManager
    @State private var showFullMap = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Gradient arka plan
                AppTheme.backgroundGradient
                    .ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Harita — saat çubuğundan başlıyor
                        mapSection
                        
                        // İçerik
                        VStack(spacing: 16) {
                            pickerSection
                            createRouteButton
                            
                            if let error = viewModel.errorMessage {
                                errorCard(error)
                            }
                            
                            if let routeData = viewModel.routeData {
                                RouteResultView(routeData: routeData)
                                    .transition(.asymmetric(
                                        insertion: .move(edge: .bottom).combined(with: .opacity),
                                        removal: .opacity
                                    ))
                            }
                            
                            if !favoritesManager.favorites.isEmpty {
                                savedRoutesSection
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        .padding(.bottom, 50)
                    }
                }
            }
            .ignoresSafeArea(edges: .top)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showFullMap) {
                FullMapView()
                    .navigationTitle("Harita")
                    .navigationBarTitleDisplayMode(.inline)
            }
        }
        .tint(AppTheme.navyLight)
        .task { await viewModel.loadCities() }
    }
    
    // MARK: - Map
    private var mapSection: some View {
        Button { showFullMap = true } label: {
            ZStack(alignment: .bottom) {
                LiveMapView()
                    .frame(height: 250)
                    .clipped()
                
                // Alt glassmorphism bar
                HStack {
                    if locationManager.isTracking {
                        speedBubble
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 9, weight: .bold))
                        Text("Tam ekran")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(.white.opacity(0.3), lineWidth: 0.5)
                    )
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
        }
        .buttonStyle(.plain)
    }
    
    private var speedBubble: some View {
        VStack(spacing: 0) {
            Text("\(locationManager.currentSpeedKmh)")
                .font(.system(size: 20, weight: .black, design: .monospaced))
                .foregroundStyle(locationManager.isOverSpeed ? .red : .white)
            Text("km/h")
                .font(.system(size: 7, weight: .bold))
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(width: 52, height: 52)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
        .clipShape(Circle())
        .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 0.5))
    }
    
    // MARK: - Pickers
    private var pickerSection: some View {
        VStack(spacing: 0) {
            CityPickerView(
                title: "NEREDEN",
                iconColor: AppTheme.success,
                selectedCity: $viewModel.fromCity,
                selectedDistrict: $viewModel.fromDistrict,
                cities: viewModel.cities,
                districts: viewModel.fromDistricts,
                onCityChanged: { viewModel.loadDistricts(for: $0, isFrom: true) }
            )
            
            // Swap — ortada, kartların arasında
            HStack {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                        viewModel.swapLocations()
                    }
                    HapticManager.impact(.light)
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(AppTheme.navyLight)
                        .frame(width: 36, height: 36)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [.white.opacity(0.5), .white.opacity(0.15)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 0.6
                                )
                        )
                        .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
                }
                .disabled(viewModel.fromCity == nil && viewModel.toCity == nil)
                .padding(.trailing, 24)
            }
            .padding(.vertical, -6)
            .zIndex(1)
            
            CityPickerView(
                title: "NEREYE",
                iconColor: AppTheme.danger,
                selectedCity: $viewModel.toCity,
                selectedDistrict: $viewModel.toDistrict,
                cities: viewModel.cities,
                districts: viewModel.toDistricts,
                onCityChanged: { viewModel.loadDistricts(for: $0, isFrom: false) }
            )
        }
    }
    
    // MARK: - Create Route
    private var createRouteButton: some View {
        Button {
            HapticManager.impact(.medium)
            Task { await viewModel.createRoute() }
        } label: {
            HStack(spacing: 8) {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                }
                Text(viewModel.isLoading ? "Sorgulanıyor..." : "Rota Oluştur")
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .glassButton(isActive: canCreateRoute)
        }
        .disabled(!canCreateRoute || viewModel.isLoading)
        .animation(.easeOut(duration: 0.2), value: canCreateRoute)
    }
    
    private var canCreateRoute: Bool {
        viewModel.fromDistrict != nil && viewModel.toDistrict != nil
    }
    
    // MARK: - Saved Routes
    private var savedRoutesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("KAYDEDILENLER")
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.secondary)
                .kerning(1.5)
                .padding(.horizontal, 4)
            
            ForEach(favoritesManager.favorites) { fav in
                HStack(spacing: 10) {
                    Button {
                        HapticManager.impact(.light)
                        Task { await viewModel.loadFromFavorite(fav) }
                    } label: {
                        HStack(spacing: 10) {
                            // Accent bar
                            RoundedRectangle(cornerRadius: 2)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.navyLight, AppTheme.accent],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 3, height: 28)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(fav.fromCityName), \(fav.fromDistrictName)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.primary)
                                Text("\(fav.toCityName), \(fav.toDistrictName)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                        }
                    }
                    
                    // Sil
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            favoritesManager.removeFavorite(fav)
                        }
                        HapticManager.impact(.light)
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 26, height: 26)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(.white.opacity(0.3), lineWidth: 0.5))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .glassCard(cornerRadius: 12, opacity: 0.08)
            }
        }
    }
    
    // MARK: - Error
    private func errorCard(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.warning)
            Text(message)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            Spacer()
            Button { viewModel.errorMessage = nil } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(12)
        .glassCard(cornerRadius: 10, opacity: 0.06)
    }
}

#Preview {
    ContentView()
        .environmentObject(RouteViewModel())
        .environmentObject(FavoritesManager())
        .environmentObject(LocationManager())
}
