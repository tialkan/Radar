import Foundation
import CoreLocation
import AVFoundation
import SwiftUI

/// Konum takibi, hız ölçümü ve radar yaklaşma uyarısı
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    private let manager = CLLocationManager()
    private var synthesizer = AVSpeechSynthesizer()
    
    // MARK: - Published
    @Published var currentLocation: CLLocation?
    @Published var currentSpeedKmh: Int = 0
    @Published var isTracking = false
    @Published var isOverSpeed = false
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    // Radar uyarı
    @Published var nearestRadar: RadarAlert?
    @Published var showRadarWarning = false
    
    // Aktif rota radarları
    private var activeRadars: [Radar] = []
    private var activeSpeedTunnels: [SpeedTunnel] = []
    private var alertedRadarIds: Set<Int> = [] // Zaten uyarı verilmiş radarlar
    
    // Uyarı mesafeleri (metre)
    private let warningDistance: Double = 2000  // 2 km — ilk uyarı
    private let criticalDistance: Double = 800  // 800 m — kritik uyarı
    private let clearDistance: Double = 500     // 500 m — geçildi, temizle
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.distanceFilter = 10 // Her 10 metrede güncelle
        manager.allowsBackgroundLocationUpdates = false
        manager.activityType = .automotiveNavigation
    }
    
    // MARK: - Başlat / Durdur
    func startTracking(radars: [Radar], tunnels: [SpeedTunnel]) {
        activeRadars = radars.filter { $0.isActive }
        activeSpeedTunnels = tunnels.filter { $0.isActive }
        alertedRadarIds.removeAll()
        
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
        isTracking = true
    }
    
    func stopTracking() {
        manager.stopUpdatingLocation()
        isTracking = false
        nearestRadar = nil
        showRadarWarning = false
        alertedRadarIds.removeAll()
    }
    
    // MARK: - CLLocationManagerDelegate
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        currentLocation = location
        
        // Hız hesapla (m/s -> km/h)
        let speed = max(location.speed, 0)
        currentSpeedKmh = Int(speed * 3.6)
        
        // Radar kontrolü
        checkNearbyRadars(from: location)
        checkSpeedTunnels(from: location)
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        authorizationStatus = status
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
    }
    
    // MARK: - Radar Yakınlık Kontrolü
    private func checkNearbyRadars(from location: CLLocation) {
        var closestAlert: RadarAlert?
        var closestDistance = Double.infinity
        
        for radar in activeRadars {
            let radarLocation = CLLocation(latitude: radar.y, longitude: radar.x)
            let distance = location.distance(from: radarLocation)
            
            if distance < closestDistance {
                closestDistance = distance
                closestAlert = RadarAlert(
                    radarId: radar.id,
                    type: .radar,
                    name: radar.provinceName ?? "Radar",
                    speedLimit: radar.speedLimit ?? 0,
                    distance: distance,
                    coordinate: radar.coordinate
                )
            }
            
            // Uyarı mesafesindeyse
            if distance <= warningDistance && !alertedRadarIds.contains(radar.id) {
                triggerWarning(for: radar, distance: distance)
                alertedRadarIds.insert(radar.id)
            }
            
            // Kritik mesafe
            if distance <= criticalDistance && alertedRadarIds.contains(radar.id) {
                triggerCriticalWarning(for: radar, distance: distance)
            }
        }
        
        // En yakın radarı güncelle
        if let alert = closestAlert, closestDistance <= warningDistance {
            DispatchQueue.main.async {
                self.nearestRadar = alert
                self.showRadarWarning = true
                self.isOverSpeed = self.currentSpeedKmh > (alert.speedLimit > 0 ? alert.speedLimit : 120)
            }
        } else {
            DispatchQueue.main.async {
                if self.showRadarWarning {
                    self.showRadarWarning = false
                    self.nearestRadar = nil
                    self.isOverSpeed = false
                }
            }
        }
    }
    
    // MARK: - Hız Koridoru Kontrolü
    private func checkSpeedTunnels(from location: CLLocation) {
        for tunnel in activeSpeedTunnels {
            let startLocation = CLLocation(latitude: tunnel.startLatY, longitude: tunnel.startLonX)
            let endLocation = CLLocation(latitude: tunnel.endLatY, longitude: tunnel.endLonX)
            
            let distToStart = location.distance(from: startLocation)
            let distToEnd = location.distance(from: endLocation)
            let minDist = min(distToStart, distToEnd)
            
            if minDist <= warningDistance && !alertedRadarIds.contains(tunnel.id + 100000) {
                triggerTunnelWarning(for: tunnel, distance: minDist)
                alertedRadarIds.insert(tunnel.id + 100000)
            }
        }
    }
    
    // MARK: - Uyarılar
    private func triggerWarning(for radar: Radar, distance: Double) {
        let distKm = String(format: "%.1f", distance / 1000)
        let limitText = radar.speedLimit != nil ? "\(radar.speedLimit!) kilometre" : ""
        
        let message = "\(distKm) kilometre ileride radar noktası. \(limitText.isEmpty ? "" : "Hız limiti \(limitText).")"
        speak(message)
        
        // Haptic feedback
        HapticManager.notification(.warning)
    }
    
    private func triggerCriticalWarning(for radar: Radar, distance: Double) {
        let distM = Int(distance)
        
        if currentSpeedKmh > (radar.speedLimit ?? 120) {
            let message = "Dikkat. \(distM) metre ileride radar. Hızınızı düşürün."
            speak(message)
            HapticManager.notification(.error)
        }
    }
    
    private func triggerTunnelWarning(for tunnel: SpeedTunnel, distance: Double) {
        let distKm = String(format: "%.1f", distance / 1000)
        let lengthText = tunnel.length != nil ? "\(tunnel.length!) kilometre uzunluğunda" : ""
        let limitText = tunnel.speedLimit != nil ? "Hız limiti \(tunnel.speedLimit!) kilometre." : ""
        
        let message = "\(distKm) kilometre ileride hız koridoru. \(lengthText). \(limitText)"
        speak(message)
        
        HapticManager.notification(.warning)
    }
    
    // MARK: - Sesli Uyarı
    private func speak(_ text: String) {
        // Mevcut konuşmayı durdur
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "tr-TR")
        utterance.rate = 0.5
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        // Audio session ayarla
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .voicePrompt)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session hatası: \(error)")
        }
        
        synthesizer.speak(utterance)
    }
}

// MARK: - Radar Alert Model
struct RadarAlert: Identifiable {
    let radarId: Int
    let type: AlertType
    let name: String
    let speedLimit: Int
    let distance: Double
    let coordinate: CLLocationCoordinate2D
    
    var id: Int { radarId }
    
    var distanceText: String {
        if distance >= 1000 {
            return String(format: "%.1f km", distance / 1000)
        }
        return "\(Int(distance)) m"
    }
    
    enum AlertType {
        case radar
        case speedTunnel
    }
}
