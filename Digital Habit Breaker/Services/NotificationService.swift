import Foundation
import UserNotifications
import Combine
import UIKit

@MainActor
class NotificationService: ObservableObject {
    @Published var isAuthorized = false
    @Published var notificationPreferences = NotificationPreferences()
    @Published var scheduledNotifications: [ScheduledNotification] = []
    @Published var showingPermissionRequest = false
    
    private let notificationCenter = UNUserNotificationCenter.current()
    private let dataManager = DataManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        checkAuthorizationStatus()
        loadNotificationPreferences()
        setupNotificationCategories()
    }
    
    // MARK: - Authorization
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await notificationCenter.requestAuthorization(options: [.alert, .badge, .sound])
            await MainActor.run {
                self.isAuthorized = granted
                if granted {
                    self.scheduleDailyNotifications()
                    self.scheduleMindfulPauseTriggers()
                }
            }
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }
    
    private func checkAuthorizationStatus() {
        notificationCenter.getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
                if self.isAuthorized {
                    self.loadScheduledNotifications()
                }
            }
        }
    }
    
    // MARK: - Notification Categories
    private func setupNotificationCategories() {
        // Daily Intentions Category
        let dailyIntentionsAction = UNNotificationAction(
            identifier: "SET_INTENTION",
            title: "Hedef Belirle",
            options: [.foreground]
        )
        
        let dailyIntentionsCategory = UNNotificationCategory(
            identifier: "DAILY_INTENTIONS",
            actions: [dailyIntentionsAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Midday Check-in Category
        let middayCheckInAction = UNNotificationAction(
            identifier: "QUICK_CHECK",
            title: "Hızlı Kontrol",
            options: [.foreground]
        )
        
        let middayCheckInCategory = UNNotificationCategory(
            identifier: "MIDDAY_CHECKIN",
            actions: [middayCheckInAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Evening Reflection Category
        let eveningReflectionAction = UNNotificationAction(
            identifier: "START_REFLECTION",
            title: "Yansıma Başlat",
            options: [.foreground]
        )
        
        let eveningReflectionCategory = UNNotificationCategory(
            identifier: "EVENING_REFLECTION",
            actions: [eveningReflectionAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Mindful Pause Category
        let mindfulPauseAction = UNNotificationAction(
            identifier: "START_PAUSE",
            title: "Duraklama Başlat",
            options: [.foreground]
        )
        
        let mindfulPauseCategory = UNNotificationCategory(
            identifier: "MINDFUL_PAUSE",
            actions: [mindfulPauseAction],
            intentIdentifiers: [],
            options: []
        )
        
        // Screen Time Alert Category
        let screenTimeAlertAction = UNNotificationAction(
            identifier: "VIEW_INSIGHTS",
            title: "İçgörüleri Gör",
            options: [.foreground]
        )
        
        let screenTimeAlertCategory = UNNotificationCategory(
            identifier: "SCREEN_TIME_ALERT",
            actions: [screenTimeAlertAction],
            intentIdentifiers: [],
            options: []
        )
        
        notificationCenter.setNotificationCategories([
            dailyIntentionsCategory,
            middayCheckInCategory,
            eveningReflectionCategory,
            mindfulPauseCategory,
            screenTimeAlertCategory
        ])
    }
    
    // MARK: - Daily Notifications
    func scheduleDailyNotifications() {
        guard isAuthorized else { return }
        
        // Remove existing daily notifications
        removeNotifications(withIdentifier: "daily")
        
        // Morning Intention (8:00 AM)
        if notificationPreferences.morningIntention {
            scheduleNotification(
                identifier: "daily_morning_intention",
                title: "Günaydın! 🌅",
                body: "Bugün ekran sürenizi nasıl yönetmek istiyorsunuz?",
                category: "DAILY_INTENTIONS",
                hour: 8,
                minute: 0,
                repeats: true
            )
        }
        
        // Midday Check-in (12:00 PM)
        if notificationPreferences.middayCheckIn {
            scheduleNotification(
                identifier: "daily_midday_checkin",
                title: "Öğle Molası ☀️",
                body: "Ekran sürenizi kontrol edin ve bir mindful duraklama yapın",
                category: "MIDDAY_CHECKIN",
                hour: 12,
                minute: 0,
                repeats: true
            )
        }
        
        // Evening Reflection (8:00 PM)
        if notificationPreferences.eveningReflection {
            scheduleNotification(
                identifier: "daily_evening_reflection",
                title: "Akşam Yansıması 🌙",
                body: "Bugünü değerlendirin ve yarın için hedefler belirleyin",
                category: "EVENING_REFLECTION",
                hour: 20,
                minute: 0,
                repeats: true
            )
        }
        
        loadScheduledNotifications()
    }
    
    // MARK: - Mindful Pause Triggers
    func scheduleMindfulPauseTriggers() {
        guard isAuthorized && notificationPreferences.mindfulPauseTriggers else { return }
        
        // Remove existing mindful pause notifications
        removeNotifications(withIdentifier: "mindful_pause")
        
        // Schedule based on user patterns
        let triggerTimes = calculateMindfulPauseTimes()
        
        for (index, time) in triggerTimes.enumerated() {
            scheduleNotification(
                identifier: "mindful_pause_\(index)",
                title: "Mindful Duraklama Zamanı 🧘‍♀️",
                body: "Ekranınızdan uzaklaşın ve birkaç dakika nefes alın",
                category: "MINDFUL_PAUSE",
                hour: time.hour,
                minute: time.minute,
                repeats: true
            )
        }
    }
    
    private func calculateMindfulPauseTimes() -> [NotificationTime] {
        var times: [NotificationTime] = []
        
        // Default times if no user data
        if notificationPreferences.customMindfulPauseTimes.isEmpty {
            times = [
                NotificationTime(hour: 10, minute: 30),  // Mid-morning
                NotificationTime(hour: 14, minute: 0),   // Early afternoon
                NotificationTime(hour: 16, minute: 30),  // Late afternoon
                NotificationTime(hour: 19, minute: 0)    // Evening
            ]
        } else {
            times = notificationPreferences.customMindfulPauseTimes
        }
        
        return times
    }
    
    // MARK: - Smart Notifications
    func scheduleSmartNotifications() {
        guard isAuthorized else { return }
        
        // Screen time threshold alerts
        if notificationPreferences.screenTimeAlerts {
            scheduleScreenTimeAlerts()
        }
        
        // Streak maintenance reminders
        if notificationPreferences.streakReminders {
            scheduleStreakReminders()
        }
        
        // Goal progress updates
        if notificationPreferences.goalProgressUpdates {
            scheduleGoalProgressUpdates()
        }
    }
    
    private func scheduleScreenTimeAlerts() {
        // Remove existing screen time alerts
        removeNotifications(withIdentifier: "screen_time_alert")
        
        // Schedule based on user's daily goal
        _ = getDailyScreenTimeGoal() // currently unused for scheduling exact times
        // Threshold-based dynamic scheduling gerçek zamanlı kullanım gerektirir; arka planda değerlendiriliyor.
    }
    
    private func scheduleStreakReminders() {
        // Remove existing streak reminders
        removeNotifications(withIdentifier: "streak_reminder")
        
        // Schedule evening reminder if user has an active streak
        if hasActiveStreak() {
            scheduleNotification(
                identifier: "streak_reminder",
                title: "Serinizi Koruyun! 🔥",
                body: "Bugün bir aktivite yaparak serinizi sürdürün",
                category: "SCREEN_TIME_ALERT",
                hour: 21,
                minute: 0,
                repeats: true
            )
        }
    }
    
    private func scheduleGoalProgressUpdates() {
        // Remove existing goal progress notifications
        removeNotifications(withIdentifier: "goal_progress")
        
        // Schedule weekly goal review
        if notificationPreferences.goalProgressUpdates {
            scheduleNotification(
                identifier: "goal_progress_weekly",
                title: "Haftalık Hedef Değerlendirmesi 📊",
                body: "Bu haftaki hedeflerinizi gözden geçirin",
                category: "SCREEN_TIME_ALERT",
                hour: 18,
                minute: 0,
                repeats: true,
                weekday: 1 // Monday
            )
        }
    }
    
    // MARK: - Notification Scheduling
    private func scheduleNotification(
        identifier: String,
        title: String,
        body: String,
        category: String,
        hour: Int,
        minute: Int,
        repeats: Bool,
        weekday: Int? = nil
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category
        content.badge = 1
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        if let weekday = weekday {
            dateComponents.weekday = weekday
        }
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: repeats)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        notificationCenter.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    // MARK: - Notification Management
    func removeNotifications(withIdentifier identifier: String) {
        notificationCenter.getPendingNotificationRequests { requests in
            let identifiersToRemove = requests
                .filter { $0.identifier.contains(identifier) }
                .map { $0.identifier }
            
            self.notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
        }
    }
    
    func removeAllNotifications() {
        notificationCenter.removeAllPendingNotificationRequests()
        scheduledNotifications.removeAll()
    }
    
    func loadScheduledNotifications() {
        notificationCenter.getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                self.scheduledNotifications = requests.map { request in
                    ScheduledNotification(
                        identifier: request.identifier,
                        title: request.content.title,
                        body: request.content.body,
                        category: request.content.categoryIdentifier,
                        scheduledDate: (request.trigger as? UNCalendarNotificationTrigger)?.nextTriggerDate()
                    )
                }
            }
        }
    }
    
    // MARK: - Background App Refresh
    func setupBackgroundAppRefresh() {
        // iOS 13+ için modern background task framework kullan
        if #available(iOS 13.0, *) {
            // BGAppRefreshTask kullanımı için hazırlık
            print("Modern background task framework kullanılıyor")
        } else {
            // Fallback for older iOS versions
            UIApplication.shared.setMinimumBackgroundFetchInterval(
                UIApplication.backgroundFetchIntervalMinimum
            )
        }
    }
    
    func handleBackgroundAppRefresh(completion: @escaping (UIBackgroundFetchResult) -> Void) {
        // Check user's screen time and send notifications if needed
        Task {
            await checkAndNotifyScreenTime()
            await checkAndNotifyStreaks()
            await checkAndNotifyGoals()
            completion(.newData)
        }
    }
    
    private func checkAndNotifyScreenTime() async {
        // Check if user has exceeded screen time thresholds
        let currentScreenTime = await getCurrentScreenTime()
        let dailyGoal = getDailyScreenTimeGoal()
        
        if currentScreenTime > dailyGoal * 0.9 {
            await sendImmediateNotification(
                title: "Ekran Süresi Uyarısı ⚠️",
                body: "Günlük hedefinizin %90'ına ulaştınız",
                category: "SCREEN_TIME_ALERT"
            )
        }
    }
    
    private func checkAndNotifyStreaks() async {
        // Check if user needs to maintain their streak
        if hasActiveStreak() && !hasActivityToday() {
            await sendImmediateNotification(
                title: "Seri Koruma Zamanı! 🔥",
                body: "Bugün bir aktivite yaparak serinizi koruyun",
                category: "SCREEN_TIME_ALERT"
            )
        }
    }
    
    private func checkAndNotifyGoals() async {
        // Check goal progress and send encouragement
        let goals = await getCurrentGoals()
        let completedGoals = goals.filter { $0.isCompleted }
        
        if completedGoals.count > 0 {
            await sendImmediateNotification(
                title: "Hedef Tamamlandı! 🎯",
                body: "\(completedGoals.count) hedefinizi tamamladınız. Tebrikler!",
                category: "SCREEN_TIME_ALERT"
            )
        }
    }
    
    func sendImmediateNotification(title: String, body: String, category: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = category
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "immediate_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        
        do {
            try await notificationCenter.add(request)
        } catch {
            print("Error sending immediate notification: \(error)")
        }
    }
    
    // MARK: - User Pattern Analysis
    func analyzeUserPatterns() -> UserNotificationPatterns {
        // Analyze when user is most active and responsive to notifications
        // This would integrate with Core Data to analyze user behavior
        return UserNotificationPatterns(
            mostActiveHours: [9, 10, 14, 15, 20, 21],
            preferredNotificationTimes: [8, 12, 20],
            responseRate: 0.75,
            averageScreenTime: 6 * 3600
        )
    }
    
    // MARK: - Helper Methods
    private func getDailyScreenTimeGoal() -> TimeInterval {
        // Get from Core Data or UserDefaults
        return 4 * 3600 // Default: 4 hours
    }
    
    private func hasActiveStreak() -> Bool {
        // Check from Core Data
        return true // Mock implementation
    }
    
    private func hasActivityToday() -> Bool {
        // Check from Core Data
        return false // Mock implementation
    }
    
    private func getCurrentGoals() async -> [ProgressGoal] {
        // Get from Core Data
        return [] // Mock implementation
    }
    
    private func getCurrentScreenTime() async -> TimeInterval {
        // Get from Screen Time API or Core Data
        return 3 * 3600 // Mock implementation
    }
    
    // MARK: - Preferences Management
    func updateNotificationPreferences(_ preferences: NotificationPreferences) {
        notificationPreferences = preferences
        saveNotificationPreferences()
        
        // Reschedule notifications based on new preferences
        if isAuthorized {
            scheduleDailyNotifications()
            scheduleMindfulPauseTriggers()
            scheduleSmartNotifications()
        }
    }
    
    private func loadNotificationPreferences() {
        // Load from UserDefaults
        if let data = UserDefaults.standard.data(forKey: "notificationPreferences"),
           let preferences = try? JSONDecoder().decode(NotificationPreferences.self, from: data) {
            notificationPreferences = preferences
        }
    }
    
    private func saveNotificationPreferences() {
        // Save to UserDefaults
        if let data = try? JSONEncoder().encode(notificationPreferences) {
            UserDefaults.standard.set(data, forKey: "notificationPreferences")
        }
    }
}

// MARK: - Models
struct NotificationPreferences: Codable, Equatable {
    var morningIntention: Bool = true
    var middayCheckIn: Bool = true
    var eveningReflection: Bool = true
    var mindfulPauseTriggers: Bool = true
    var screenTimeAlerts: Bool = true
    var streakReminders: Bool = true
    var goalProgressUpdates: Bool = true
    var customMindfulPauseTimes: [NotificationTime] = []
    var quietHoursStart: NotificationTime = NotificationTime(hour: 22, minute: 0)
    var quietHoursEnd: NotificationTime = NotificationTime(hour: 8, minute: 0)
    var soundEnabled: Bool = true
    var vibrationEnabled: Bool = true
}

struct NotificationTime: Codable, Equatable, Hashable, Identifiable {
    var id: String { "\(hour)-\(minute)" }
    let hour: Int
    let minute: Int
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let date = Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? Date()
        return formatter.string(from: date)
    }
}

struct ScheduledNotification: Identifiable {
    let id = UUID()
    let identifier: String
    let title: String
    let body: String
    let category: String
    let scheduledDate: Date?
}

struct UserNotificationPatterns {
    let mostActiveHours: [Int]
    let preferredNotificationTimes: [Int]
    let responseRate: Double
    let averageScreenTime: TimeInterval
}
