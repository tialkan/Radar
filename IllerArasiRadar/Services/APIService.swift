import Foundation

actor APIService {
    static let shared = APIService()
    
    private let baseURL = "https://www.icisleri.gov.tr"
    private let session: URLSession
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - İlleri Getir
    func fetchCities() async throws -> [City] {
        let url = URL(string: "\(baseURL)/ISAYWebPart/PolGenControlPointV2/GetCities")!
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        let cities = try JSONDecoder().decode([City].self, from: data)
        return cities.sorted { $0.Name.localizedCompare($1.Name) == .orderedAscending }
    }
    
    // MARK: - İlçeleri Getir
    func fetchDistricts(cityId: Int) async throws -> [District] {
        var components = URLComponents(string: "\(baseURL)/ISAYWebPart/PolGenControlPointV2/GetDistricts")!
        components.queryItems = [URLQueryItem(name: "cityId", value: String(cityId))]
        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        let districts = try JSONDecoder().decode([District].self, from: data)
        return districts.sorted { $0.Name.localizedCompare($1.Name) == .orderedAscending }
    }
    
    // MARK: - Rota Oluştur
    func createRoute(
        fromLatitude: Double,
        fromLongitude: Double,
        toLatitude: Double,
        toLongitude: Double,
        fromDistrictId: Int,
        toDistrictId: Int
    ) async throws -> RouteData {
        let url = URL(string: "\(baseURL)/ISAYWebPart/PolGenControlPointV2/CreateRoute")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let bodyParams = [
            "fromLatitude=\(fromLatitude)",
            "fromLongitude=\(fromLongitude)",
            "toLatitude=\(toLatitude)",
            "toLongitude=\(toLongitude)",
            "fromDistrictId=\(fromDistrictId)",
            "toDistrictId=\(toDistrictId)"
        ].joined(separator: "&")
        
        request.httpBody = bodyParams.data(using: .utf8)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        let routeResponse = try JSONDecoder().decode(RouteResponse.self, from: data)
        
        guard routeResponse.success, let routeData = routeResponse.data else {
            throw APIError.serverError(routeResponse.message ?? "Veri alınamadı")
        }
        
        return routeData
    }
}

// MARK: - API Errors
enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case serverError(String)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Geçersiz URL"
        case .invalidResponse:
            return "Sunucudan geçersiz yanıt alındı"
        case .decodingError:
            return "Veri işlenemedi"
        case .serverError(let message):
            return message
        case .networkError(let error):
            return "Bağlantı hatası: \(error.localizedDescription)"
        }
    }
}
