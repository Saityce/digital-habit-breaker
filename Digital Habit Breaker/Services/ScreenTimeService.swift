import Foundation
import DeviceActivity
import FamilyControls
import ManagedSettings
import SwiftUI

@MainActor
class ScreenTimeService: ObservableObject {
    @Published var isAuthorized = false
    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var dailyScreenTime: TimeInterval = 0
    @Published var weeklyScreenTime: TimeInterval = 0
    @Published var appUsageData: [AppUsage] = []
    @Published var errorMessage: String?
    
    private let center = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()
    private let deviceActivityCenter = DeviceActivityCenter()
    
    init() {
        #if targetEnvironment(simulator)
        // Simülatörde yetki sürecini atla, mock veri ile çalış
        self.authorizationStatus = .approved
        self.isAuthorized = true
        #else
        checkAuthorizationStatus()
        #endif
    }
    
    func requestAuthorization() async -> Bool {
        #if targetEnvironment(simulator)
        // Simülatörde her zaman onaylı olarak kabul et
        return true
        #else
        do {
            let center = AuthorizationCenter.shared
            let status = await center.requestAuthorization(for: .individual)
            return status == .approved
        } catch {
            print("Screen Time izni isteme hatası: \(error)")
            return false
        }
        #endif
    }
    
    func checkAuthorizationStatus() {
        // FamilyControls.AuthorizationStatus -> our AuthorizationStatus mapping
        #if targetEnvironment(simulator)
        authorizationStatus = .approved
        isAuthorized = true
        #else
        switch center.authorizationStatus {
        case .notDetermined:
            authorizationStatus = .notDetermined
            isAuthorized = false
        case .denied:
            authorizationStatus = .denied
            isAuthorized = false
        case .approved:
            authorizationStatus = .approved
            isAuthorized = true
        @unknown default:
            authorizationStatus = .notDetermined
            isAuthorized = false
        }
        #endif
        
        if isAuthorized {
            startMonitoring()
        }
    }
    
    private func startMonitoring() {
        #if targetEnvironment(simulator)
        return
        #endif
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        
        let activity = DeviceActivityName("daily-monitoring")
        
        do {
            try deviceActivityCenter.startMonitoring(activity, during: schedule)
        } catch {
            errorMessage = "İzleme başlatılamadı: \(error.localizedDescription)"
        }
    }
    
    func fetchDailyScreenTime() async {
        // Simulator: her durumda mock veri yükle
        #if targetEnvironment(simulator)
        await loadMockData()
        return
        #endif
        
        guard isAuthorized else {
            await MainActor.run {
                self.errorMessage = "Screen Time yetkisi gerekli"
            }
            return
        }
        
        await loadRealScreenTimeData()
    }
    
    private func loadMockData() async {
        await MainActor.run {
            self.dailyScreenTime = TimeInterval.random(in: 2 * 3600...8 * 3600) // 2-8 saat
            self.weeklyScreenTime = self.dailyScreenTime * 7
            
            self.appUsageData = [
                AppUsage(appName: "Instagram", usageTime: TimeInterval.random(in: 1800...7200), sessions: Int.random(in: 5...20)),
                AppUsage(appName: "TikTok", usageTime: TimeInterval.random(in: 900...5400), sessions: Int.random(in: 3...15)),
                AppUsage(appName: "YouTube", usageTime: TimeInterval.random(in: 1200...3600), sessions: Int.random(in: 2...10)),
                AppUsage(appName: "WhatsApp", usageTime: TimeInterval.random(in: 600...1800), sessions: Int.random(in: 10...30)),
                AppUsage(appName: "Safari", usageTime: TimeInterval.random(in: 300...1200), sessions: Int.random(in: 5...15))
            ]
        }
    }
    
    private func loadRealScreenTimeData() async {
        // DeviceActivity framework ile gerçek veri çekme
        // Bu kısım gerçek cihazda çalışacak
        // Şimdilik mock data kullanıyoruz
        await loadMockData()
    }
    
    func getAppUsagePercentage(for appName: String) -> Double {
        guard dailyScreenTime > 0 else { return 0 }
        let appUsage = appUsageData.first { $0.appName == appName }
        return (appUsage?.usageTime ?? 0) / dailyScreenTime * 100
    }
    
    func getTopApps(limit: Int = 5) -> [AppUsage] {
        return Array(appUsageData.sorted { $0.usageTime > $1.usageTime }.prefix(limit))
    }
    
    func scheduleDeviceActivity() -> DeviceActivitySchedule? {
        #if targetEnvironment(simulator)
        return nil
        #else
        guard isAuthorized else {
            return nil
        }
        
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 22, minute: 0),
            intervalEnd: DateComponents(hour: 6, minute: 0),
            repeats: true
        )
        return schedule
        #endif
    }
    
    func getCurrentRestrictions() -> ManagedSettingsStore {
        #if targetEnvironment(simulator)
        return ManagedSettingsStore()
        #else
        guard isAuthorized else {
            return ManagedSettingsStore()
        }
        
        let store = ManagedSettingsStore()
        return store
        #endif
    }
}

// MARK: - Authorization Status
enum AuthorizationStatus {
    case notDetermined
    case denied
    case approved
    
    var description: String {
        switch self {
        case .notDetermined:
            return "Henüz karar verilmedi"
        case .denied:
            return "Reddedildi"
        case .approved:
            return "Onaylandı"
        }
    }
}

// MARK: - App Usage Model
struct AppUsage: Identifiable {
    let id = UUID()
    let appName: String
    let usageTime: TimeInterval
    let sessions: Int
    let timestamp: Date = Date()
    
    var formattedUsageTime: String {
        let hours = Int(usageTime) / 3600
        let minutes = Int(usageTime) % 3600 / 60
        return "\(hours)sa \(minutes)dk"
    }
}
