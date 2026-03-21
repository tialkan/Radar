import Foundation
import CoreLocation

// MARK: - City (İl)
struct City: Codable, Identifiable, Hashable {
    let Id: Int
    let Name: String
    
    var id: Int { Id }
}

// MARK: - District (İlçe)
struct District: Codable, Identifiable, Hashable {
    let Id: Int
    let Name: String
    let Latitude: Double
    let Longitude: Double
    
    var id: Int { Id }
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: Latitude, longitude: Longitude)
    }
}

// MARK: - Route Response
struct RouteResponse: Codable {
    let success: Bool
    let message: String?
    let data: RouteData?
}

// MARK: - Route Data
struct RouteData: Codable, Identifiable, Equatable {
    static func == (lhs: RouteData, rhs: RouteData) -> Bool {
        lhs.FromDistrict == rhs.FromDistrict && lhs.ToDistrict == rhs.ToDistrict &&
        lhs.RadarCount == rhs.RadarCount && lhs.ControlPointCount == rhs.ControlPointCount
    }
    
    let FromDistrict: String
    let ToDistrict: String
    let RadarCount: Int
    let ControlPointCount: Int
    let CorridorCount: Int
    let Cities: [CityStats]
    let Radars: [Radar]
    let SpeedTunnels: [SpeedTunnel]
    let Coordinates: [Coordinate]
    
    var id: String { "\(FromDistrict)-\(ToDistrict)" }
    
    var totalCheckpoints: Int {
        RadarCount + ControlPointCount + CorridorCount
    }
    
    /// Rota koordinatlarını CLLocationCoordinate2D olarak döndürür
    var routeCoordinates: [CLLocationCoordinate2D] {
        Coordinates.map { $0.clCoordinate }
    }
}

// MARK: - City Stats
struct CityStats: Codable, Identifiable, Hashable {
    let City: String
    let Radarli: Int
    let Radarsiz: Int
    
    var id: String { City }
    
    var total: Int { Radarli + Radarsiz }
    var hasData: Bool { Radarli > 0 || Radarsiz > 0 }
}

// MARK: - Radar
struct Radar: Codable, Identifiable {
    let id: Int
    let code: String?
    let name: String?
    let provinceName: String?
    let provinceCode: Int?
    let districtName: String?
    let districtCode: Int?
    let activity: Int
    let owner: Int
    let speedLimit: Int?
    let vehicleType: Int?
    let direction: String?
    let length: Int?
    let x: Double  // longitude
    let y: Double  // latitude
    let wkt: String?
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: y, longitude: x)
    }
    
    /// Sadece aktif ve EGM radarları gösterilir
    var isActive: Bool {
        activity == 3 && owner == 2
    }
    
    var speedLimitText: String {
        guard let limit = speedLimit else { return "?" }
        return "\(limit) km/h"
    }
}

// MARK: - Speed Tunnel (Hız Koridoru)
struct SpeedTunnel: Codable, Identifiable {
    let id: Int
    let code: String?
    let name: String?
    let provinceName: String?
    let provinceCode: Int?
    let districtName: String?
    let districtCode: Int?
    let activity: Int
    let owner: Int
    let speedLimit: Int?
    let vehicleType: Int?
    let direction: String?
    let length: Int?
    let startLonX: Double
    let startLatY: Double
    let endLonX: Double
    let endLatY: Double
    let wkt: String?
    let coordinates: [Coordinate]?
    
    var isActive: Bool {
        activity == 3
    }
    
    var startCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: startLatY, longitude: startLonX)
    }
    
    var endCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: endLatY, longitude: endLonX)
    }
    
    var tunnelCoordinates: [CLLocationCoordinate2D] {
        coordinates?.map { $0.clCoordinate } ?? []
    }
    
    var lengthText: String {
        guard let l = length else { return "?" }
        return "\(l) km"
    }
    
    var speedLimitText: String {
        guard let limit = speedLimit else { return "?" }
        return "\(limit) km/h"
    }
}

// MARK: - Coordinate
struct Coordinate: Codable {
    let x: Double  // longitude
    let y: Double  // latitude
    
    var clCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: y, longitude: x)
    }
}

// MARK: - Favorite Route
struct FavoriteRoute: Codable, Identifiable, Hashable {
    let id: UUID
    let fromCityName: String
    let fromDistrictName: String
    let fromCityId: Int
    let fromDistrictId: Int
    let fromLatitude: Double
    let fromLongitude: Double
    let toCityName: String
    let toDistrictName: String
    let toCityId: Int
    let toDistrictId: Int
    let toLatitude: Double
    let toLongitude: Double
    let createdAt: Date
    
    var displayTitle: String {
        "\(fromCityName)/\(fromDistrictName) → \(toCityName)/\(toDistrictName)"
    }
    
    var shortTitle: String {
        "\(fromCityName) → \(toCityName)"
    }
}
