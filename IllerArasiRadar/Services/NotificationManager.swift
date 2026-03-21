import Foundation
import UserNotifications

class NotificationManager: ObservableObject {
    static let shared = NotificationManager()
    @Published var isAuthorized = false
    
    private init() { checkAuthorization() }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async { self.isAuthorized = granted }
        }
    }
    
    func checkAuthorization() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async { self.isAuthorized = settings.authorizationStatus == .authorized }
        }
    }
    
    func sendRouteNotification(from: String, to: String, radarCount: Int, controlCount: Int, corridorCount: Int) {
        guard isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = "\(from) — \(to)"
        var parts = [String]()
        if radarCount > 0 { parts.append("\(radarCount) radar") }
        if controlCount > 0 { parts.append("\(controlCount) kontrol noktasi") }
        if corridorCount > 0 { parts.append("\(corridorCount) hiz koridoru") }
        content.body = parts.joined(separator: " · ")
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger))
    }
}
