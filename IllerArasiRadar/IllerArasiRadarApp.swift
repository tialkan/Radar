import SwiftUI

@main
struct IllerArasiRadarApp: App {
    @StateObject private var viewModel = RouteViewModel()
    @StateObject private var favoritesManager = FavoritesManager()
    @StateObject private var locationManager = LocationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .environmentObject(favoritesManager)
                .environmentObject(locationManager)
        }
    }
}
