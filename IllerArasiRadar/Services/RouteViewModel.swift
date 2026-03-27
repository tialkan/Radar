import Foundation
import SwiftUI

@MainActor
class RouteViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var cities: [City] = []
    @Published var fromDistricts: [District] = []
    @Published var toDistricts: [District] = []
    
    @Published var fromCity: City?
    @Published var toCity: City?
    @Published var fromDistrict: District?
    @Published var toDistrict: District?
    
    @Published var routeData: RouteData?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let api = APIService.shared
    
    // MARK: - Load Cities
    func loadCities() async {
        do {
            cities = try await api.fetchCities()
        } catch {
            errorMessage = "İl listesi yüklenemedi. İnternet bağlantınızı kontrol edin."
        }
    }
    
    func refreshCities() async {
        cities = []
        await loadCities()
    }
    
    // MARK: - Load Districts
    func loadDistricts(for city: City?, isFrom: Bool) {
        guard let city = city else {
            if isFrom {
                fromDistricts = []
                fromDistrict = nil
            } else {
                toDistricts = []
                toDistrict = nil
            }
            return
        }
        
        Task {
            do {
                let districts = try await api.fetchDistricts(cityId: city.Id)
                if isFrom {
                    fromDistricts = districts
                    fromDistrict = nil
                } else {
                    toDistricts = districts
                    toDistrict = nil
                }
            } catch {
                errorMessage = "\(city.Name) ilçeleri yüklenemedi. Lütfen tekrar deneyin."
            }
        }
    }
    
    // MARK: - Create Route
    func createRoute() async {
        guard let fromDist = fromDistrict, let toDist = toDistrict else {
            errorMessage = "Lütfen başlangıç ve varış noktalarını seçin."
            return
        }
        
        isLoading = true
        errorMessage = nil
        routeData = nil
        
        do {
            let data = try await api.createRoute(
                fromLatitude: fromDist.Latitude,
                fromLongitude: fromDist.Longitude,
                toLatitude: toDist.Latitude,
                toLongitude: toDist.Longitude,
                fromDistrictId: fromDist.Id,
                toDistrictId: toDist.Id
            )
            
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                routeData = data
            }
            
            // Push notification gönder
            NotificationManager.shared.sendRouteNotification(
                from: data.FromDistrict,
                to: data.ToDistrict,
                radarCount: data.RadarCount,
                controlCount: data.ControlPointCount,
                corridorCount: data.CorridorCount
            )
        } catch {
            let nsError = error as NSError
            if nsError.code == NSURLErrorNotConnectedToInternet || nsError.code == NSURLErrorTimedOut {
                errorMessage = "İnternet bağlantısı yok. Lütfen bağlantınızı kontrol edin."
            } else if nsError.code == NSURLErrorCannotFindHost || nsError.code == NSURLErrorCannotConnectToHost {
                errorMessage = "Sunucuya ulaşılamıyor. Lütfen daha sonra tekrar deneyin."
            } else {
                errorMessage = "Rota oluşturulamadı. Lütfen tekrar deneyin."
            }
        }
        
        isLoading = false
    }
    
    // MARK: - Swap Locations
    func swapLocations() {
        let tempCity = fromCity
        let tempDistrict = fromDistrict
        let tempDistricts = fromDistricts
        
        fromCity = toCity
        fromDistrict = toDistrict
        fromDistricts = toDistricts
        
        toCity = tempCity
        toDistrict = tempDistrict
        toDistricts = tempDistricts
        
        // Sonuçları temizle
        routeData = nil
        errorMessage = nil
    }
    
    // MARK: - Create Route from Favorite
    func loadFromFavorite(_ favorite: FavoriteRoute) async {
        // İlleri bul
        fromCity = cities.first { $0.Name == favorite.fromCityName }
        toCity = cities.first { $0.Name == favorite.toCityName }
        
        // İlçeleri yükle
        if let fc = fromCity {
            do {
                fromDistricts = try await api.fetchDistricts(cityId: fc.Id)
                fromDistrict = fromDistricts.first { $0.Id == favorite.fromDistrictId }
            } catch { }
        }
        
        if let tc = toCity {
            do {
                toDistricts = try await api.fetchDistricts(cityId: tc.Id)
                toDistrict = toDistricts.first { $0.Id == favorite.toDistrictId }
            } catch { }
        }
        
        // Rotayı oluştur
        await createRoute()
    }
}
