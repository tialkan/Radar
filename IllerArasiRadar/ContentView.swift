import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: RouteViewModel
    @EnvironmentObject var favoritesManager: FavoritesManager
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var settingsManager: SettingsManager
    @EnvironmentObject var storeManager: StoreManager
    @StateObject private var cacheService = CacheService.shared
    @Environment(\.colorScheme) var colorScheme
    @State private var showFullMap = false
    @State private var showSettings = false

    private var background: LinearGradient {
        colorScheme == .dark ? AppTheme.darkBackgroundGradient : AppTheme.backgroundGradient
    }

    var body: some View {
        NavigationStack {
            ZStack {
                background.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        mapCard

                        VStack(spacing: 16) {
                            pickerSection

                            if let routeData = viewModel.routeData {
                                HStack {
                                    RiskScoreBadge(score: routeData.riskScore, compact: true)
                                    Spacer()
                                }
                                .padding(.horizontal, 4)
                                .transition(.move(edge: .top).combined(with: .opacity))
                            }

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

                            if storeManager.isPro && !cacheService.cachedRoutes.isEmpty {
                                cachedRoutesSection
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
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(settingsManager)
                .environmentObject(NotificationManager.shared)
        }
        .sheet(isPresented: $viewModel.showPremiumPaywall) {
            PremiumView()
                .environmentObject(storeManager)
        }
    }

    // MARK: - Harita kartı (yuvarlak köşeli, gölgeli, floating butonlar)
    private var mapCard: some View {
        ZStack(alignment: .bottom) {
            Button { showFullMap = true } label: {
                LiveMapView()
                    .frame(height: 240)
                    .clipped()
            }
            .buttonStyle(.plain)

            // Alt gradient fade
            LinearGradient(
                colors: [.clear, (colorScheme == .dark ? Color(red: 0.07, green: 0.08, blue: 0.13) : Color(red: 0.94, green: 0.95, blue: 0.98)).opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 80)
            .allowsHitTesting(false)

            // Overlay butonlar
            HStack(alignment: .bottom) {
                if locationManager.isTracking {
                    speedBubble
                        .transition(.scale.combined(with: .opacity))
                }

                Spacer()

                VStack(spacing: 8) {
                    // Ayarlar
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(.white.opacity(0.25), lineWidth: 0.5))
                            .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                    }
                    .buttonStyle(.plain)

                    // Tam ekran harita
                    Button { showFullMap = true } label: {
                        Image(systemName: "arrow.up.left.and.arrow.down.right")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 34, height: 34)
                            .background(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(.white.opacity(0.25), lineWidth: 0.5))
                            .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 12)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: locationManager.isTracking)
        }
        // Yuvarlak köşeli kart görünümü
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: colorScheme == .dark
                            ? [.white.opacity(0.10), .white.opacity(0.03)]
                            : [.white.opacity(0.70), .white.opacity(0.15)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.8
                )
        )
        .shadow(
            color: colorScheme == .dark ? .black.opacity(0.4) : .black.opacity(0.12),
            radius: 20, x: 0, y: 8
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var speedBubble: some View {
        VStack(spacing: 0) {
            Text("\(locationManager.currentSpeedKmh)")
                .font(.system(size: 20, weight: .black, design: .monospaced))
                .foregroundStyle(locationManager.isOverSpeed ? AppTheme.danger : .white)
                .monospacedDigit()
            Text("km/h")
                .font(.system(size: 7, weight: .bold))
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(width: 54, height: 54)
        .background(.ultraThinMaterial)
        .environment(\.colorScheme, .dark)
        .clipShape(Circle())
        .overlay(
            Circle().stroke(
                locationManager.isOverSpeed ? AppTheme.danger.opacity(0.8) : .white.opacity(0.25),
                lineWidth: locationManager.isOverSpeed ? 1.5 : 0.5
            )
        )
        .shadow(color: locationManager.isOverSpeed ? AppTheme.danger.opacity(0.4) : .black.opacity(0.2), radius: 8, y: 3)
    }

    // MARK: - Picker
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
                            Circle().stroke(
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

    // MARK: - Rota Oluştur butonu
    private var createRouteButton: some View {
        VStack(spacing: 8) {
            Button {
                HapticManager.impact(.medium)
                Task { await viewModel.createRoute() }
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isLoading {
                        ProgressView().tint(.white).scaleEffect(0.85)
                    } else {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 13, weight: .bold))
                    }
                    Text(viewModel.isLoading ? "Sorgulanıyor..." : "Rota Sorgula")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .glassButton(isActive: canCreateRoute)
            }
            .disabled(!canCreateRoute || viewModel.isLoading)
            .animation(.easeOut(duration: 0.2), value: canCreateRoute)

            if !storeManager.isPro {
                HStack(spacing: 4) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                    Text("Bugün \(storeManager.remainingFreeQueries) ücretsiz sorgu hakkınız kaldı")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                    Spacer()
                    Button {
                        viewModel.showPremiumPaywall = true
                    } label: {
                        Text("Pro'ya Geç →")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AppTheme.accent)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

    private var canCreateRoute: Bool {
        viewModel.fromDistrict != nil && viewModel.toDistrict != nil
    }

    // MARK: - Kaydedilen Rotalar
    private var savedRoutesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("KAYDEDİLENLER")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
                    .kerning(1.5)
                Spacer()
                Image(systemName: "bookmark.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(AppTheme.navyLight.opacity(0.6))
            }
            .padding(.horizontal, 4)

            ForEach(favoritesManager.favorites) { fav in
                HStack(spacing: 10) {
                    Button {
                        HapticManager.impact(.light)
                        Task { await viewModel.loadFromFavorite(fav) }
                    } label: {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.navyLight, AppTheme.accent],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )
                                .frame(width: 3, height: 30)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(fav.fromCityName), \(fav.fromDistrictName)")
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.primary)
                                HStack(spacing: 3) {
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 8, weight: .bold))
                                        .foregroundStyle(AppTheme.accent.opacity(0.7))
                                    Text("\(fav.toCityName), \(fav.toDistrictName)")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                }
                            }

                            Spacer()
                        }
                    }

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
                            .overlay(Circle().stroke(.white.opacity(0.25), lineWidth: 0.5))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .glassCard(cornerRadius: 12, opacity: 0.08)
            }
        }
    }

    // MARK: - Önbellekteki Rotalar
    private var cachedRoutesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("ÖNBELLEKTE")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
                    .kerning(1.5)
                Spacer()
                Image(systemName: "internaldrive.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 4)

            ForEach(cacheService.cachedRoutes.prefix(3)) { item in
                Button {
                    HapticManager.impact(.light)
                    viewModel.loadFromCache(item)
                } label: {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.blue.opacity(0.55))
                            .frame(width: 3, height: 30)

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.displayTitle)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.primary)
                            Text(item.timeAgo)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "wifi.slash")
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .glassCard(cornerRadius: 12, opacity: 0.08)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Hata kartı
    private func errorCard(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.warning)

            Text(message)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            Button { viewModel.errorMessage = nil } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(.tertiary)
                    .frame(width: 22, height: 22)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
        .padding(14)
        .glassCard(cornerRadius: 12, opacity: 0.06)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppTheme.warning.opacity(0.2), lineWidth: 0.8)
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(RouteViewModel())
        .environmentObject(FavoritesManager())
        .environmentObject(LocationManager())
}
