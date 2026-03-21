import Foundation

class FavoritesManager: ObservableObject {
    @Published var favorites: [FavoriteRoute] = []
    
    private let storageKey = "savedFavoriteRoutes"
    
    init() {
        loadFavorites()
    }
    
    // MARK: - Favori Ekle
    func addFavorite(
        fromCity: City,
        fromDistrict: District,
        toCity: City,
        toDistrict: District
    ) {
        let favorite = FavoriteRoute(
            id: UUID(),
            fromCityName: fromCity.Name,
            fromDistrictName: fromDistrict.Name,
            fromCityId: fromCity.Id,
            fromDistrictId: fromDistrict.Id,
            fromLatitude: fromDistrict.Latitude,
            fromLongitude: fromDistrict.Longitude,
            toCityName: toCity.Name,
            toDistrictName: toDistrict.Name,
            toCityId: toCity.Id,
            toDistrictId: toDistrict.Id,
            toLatitude: toDistrict.Latitude,
            toLongitude: toDistrict.Longitude,
            createdAt: Date()
        )
        
        // Aynı rota zaten favorilerde mi kontrol et
        guard !favorites.contains(where: {
            $0.fromDistrictId == favorite.fromDistrictId &&
            $0.toDistrictId == favorite.toDistrictId
        }) else { return }
        
        favorites.insert(favorite, at: 0)
        saveFavorites()
    }
    
    // MARK: - Favori Sil
    func removeFavorite(_ favorite: FavoriteRoute) {
        favorites.removeAll { $0.id == favorite.id }
        saveFavorites()
    }
    
    func removeFavorites(at offsets: IndexSet) {
        favorites.remove(atOffsets: offsets)
        saveFavorites()
    }
    
    // MARK: - Favori mi kontrol et
    func isFavorite(fromDistrictId: Int, toDistrictId: Int) -> Bool {
        favorites.contains {
            $0.fromDistrictId == fromDistrictId &&
            $0.toDistrictId == toDistrictId
        }
    }
    
    // MARK: - Kaydetme / Yükleme
    private func saveFavorites() {
        guard let data = try? JSONEncoder().encode(favorites) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
    
    private func loadFavorites() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([FavoriteRoute].self, from: data)
        else { return }
        favorites = saved
    }
}
