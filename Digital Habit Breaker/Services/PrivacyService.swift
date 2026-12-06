import Foundation
import Combine

class PrivacyService: ObservableObject {
    @Published var hasUserConsent = false
    @Published var dataRetentionDays = 30
    @Published var analyticsEnabled = false
    @Published var crashReportingEnabled = false
    
    private let userDefaults = UserDefaults.standard
    private let consentKey = "user_consent_given"
    private let retentionKey = "data_retention_days"
    private let analyticsKey = "analytics_enabled"
    private let crashReportingKey = "crash_reporting_enabled"
    
    init() {
        loadPrivacySettings()
    }
    
    private func loadPrivacySettings() {
        hasUserConsent = userDefaults.bool(forKey: consentKey)
        dataRetentionDays = userDefaults.integer(forKey: retentionKey)
        if dataRetentionDays == 0 { dataRetentionDays = 30 }
        analyticsEnabled = userDefaults.bool(forKey: analyticsKey)
        crashReportingEnabled = userDefaults.bool(forKey: crashReportingKey)
    }
    
    func requestUserConsent() async -> Bool {
        // Kullanıcıdan açık rıza alma
        await MainActor.run {
            // Bu kısım UI'da consent dialog ile yapılacak
            // Şimdilik true döndürüyoruz
            self.hasUserConsent = true
        }
        
        userDefaults.set(hasUserConsent, forKey: consentKey)
        return hasUserConsent
    }
    
    func updateDataRetention(days: Int) {
        dataRetentionDays = max(7, min(365, days)) // 7-365 gün arası
        userDefaults.set(dataRetentionDays, forKey: retentionKey)
    }
    
    func toggleAnalytics(enabled: Bool) {
        analyticsEnabled = enabled
        userDefaults.set(analyticsEnabled, forKey: analyticsKey)
    }
    
    func toggleCrashReporting(enabled: Bool) {
        crashReportingEnabled = enabled
        userDefaults.set(crashReportingKey, forKey: crashReportingKey)
    }
    
    func canCollectData() -> Bool {
        return hasUserConsent && isDataRetentionValid()
    }
    
    private func isDataRetentionValid() -> Bool {
        // Veri saklama süresi kontrolü
        return dataRetentionDays > 0
    }
    
    func getPrivacySummary() -> PrivacySummary {
        return PrivacySummary(
            hasConsent: hasUserConsent,
            dataRetentionDays: dataRetentionDays,
            analyticsEnabled: analyticsEnabled,
            crashReportingEnabled: crashReportingEnabled,
            lastUpdated: Date()
        )
    }
    
    func exportUserData() -> UserDataExport {
        // Kullanıcı verilerini export etme
        return UserDataExport(
            exportDate: Date(),
            dataTypes: ["screen_time", "app_usage", "mindful_pauses"],
            format: "json"
        )
    }
    
    func deleteUserData() async {
        // Kullanıcı verilerini silme
        await MainActor.run {
            // Core Data temizleme işlemleri burada yapılacak
            self.hasUserConsent = false
            self.userDefaults.set(false, forKey: self.consentKey)
        }
    }
}

// MARK: - Privacy Models
struct PrivacySummary {
    let hasConsent: Bool
    let dataRetentionDays: Int
    let analyticsEnabled: Bool
    let crashReportingEnabled: Bool
    let lastUpdated: Date
}

struct UserDataExport {
    let exportDate: Date
    let dataTypes: [String]
    let format: String
}
