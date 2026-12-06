import Foundation
import UIKit
import BackgroundTasks
import Combine

@MainActor
class BackgroundTaskService: ObservableObject {
    @Published var isBackgroundRefreshEnabled = false
    @Published var lastBackgroundRefresh: Date?
    @Published var backgroundRefreshCount = 0
    
    private let notificationService: NotificationService
    private let dataManager = DataManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    // Background task identifiers
    private let screenTimeMonitoringTask = "com.habitbreaker.DigitalHabitBreaker.screenTimeMonitoring"
    private let dataSyncTask = "com.habitbreaker.DigitalHabitBreaker.dataSync"
    private let notificationTask = "com.habitbreaker.DigitalHabitBreaker.notifications"
    
    init(notificationService: NotificationService) {
        self.notificationService = notificationService
        setupBackgroundTasks()
        checkBackgroundRefreshStatus()
    }
    
    // MARK: - Background Task Setup
    private func setupBackgroundTasks() {
        // Register background tasks
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: screenTimeMonitoringTask,
            using: nil
        ) { task in
            self.handleScreenTimeMonitoring(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: dataSyncTask,
            using: nil
        ) { task in
            self.handleDataSync(task: task as! BGAppRefreshTask)
        }
        
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: notificationTask,
            using: nil
        ) { task in
            self.handleNotificationTask(task: task as! BGAppRefreshTask)
        }
        
        // Schedule background tasks
        scheduleBackgroundTasks()
    }
    
    private func scheduleBackgroundTasks() {
        scheduleScreenTimeMonitoring()
        scheduleDataSync()
        scheduleNotificationTask()
    }
    
    private func scheduleScreenTimeMonitoring() {
        let request = BGAppRefreshTaskRequest(identifier: screenTimeMonitoringTask)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60) // 15 minutes from now
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule screen time monitoring: \(error)")
        }
    }
    
    private func scheduleDataSync() {
        let request = BGAppRefreshTaskRequest(identifier: dataSyncTask)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 4 * 60 * 60) // 4 hours from now
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule data sync: \(error)")
        }
    }
    
    private func scheduleNotificationTask() {
        let request = BGAppRefreshTaskRequest(identifier: notificationTask)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 30 * 60) // 30 minutes from now
        
        do {
            try BGTaskScheduler.shared.submit(request)
        } catch {
            print("Could not schedule notification task: \(error)")
        }
    }
    
    // MARK: - Background Task Handlers
    private func handleScreenTimeMonitoring(task: BGAppRefreshTask) {
        // Set up task expiration
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        // Perform screen time monitoring
        Task {
            await monitorScreenTime()
            
            // Schedule next monitoring
            scheduleScreenTimeMonitoring()
            
            // Mark task as completed
            task.setTaskCompleted(success: true)
        }
    }
    
    private func handleDataSync(task: BGAppRefreshTask) {
        // Set up task expiration
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        // Perform data sync
        Task {
            await syncData()
            
            // Schedule next sync
            scheduleDataSync()
            
            // Mark task as completed
            task.setTaskCompleted(success: true)
        }
    }
    
    private func handleNotificationTask(task: BGAppRefreshTask) {
        // Set up task expiration
        task.expirationHandler = {
            task.setTaskCompleted(success: false)
        }
        
        // Perform notification tasks
        Task {
            await processNotifications()
            
            // Schedule next notification task
            scheduleNotificationTask()
            
            // Mark task as completed
            task.setTaskCompleted(success: true)
        }
    }
    
    // MARK: - Background Task Operations
    private func monitorScreenTime() async {
        // Check current screen time and compare with goals
        let currentScreenTime = await getCurrentScreenTime()
        let dailyGoal = getDailyScreenTimeGoal()
        
        // Update Core Data with current screen time
        await updateScreenTimeData(currentScreenTime)
        
        // Check if notifications should be sent
        if currentScreenTime > dailyGoal * 0.75 {
            await sendScreenTimeAlert(threshold: 75, current: currentScreenTime, goal: dailyGoal)
        }
        
        // Update background refresh status
        await MainActor.run {
            self.lastBackgroundRefresh = Date()
            self.backgroundRefreshCount += 1
        }
    }
    
    private func syncData() async {
        // Sync Core Data with CloudKit
        // Manual lightweight sync placeholder (CloudKit otomatik). Gerekirse buraya özel bir senk fonksiyonu eklenebilir.
        
        // Update local analytics
        await updateLocalAnalytics()
        
        // Update background refresh status
        await MainActor.run {
            self.lastBackgroundRefresh = Date()
            self.backgroundRefreshCount += 1
        }
    }
    
    private func processNotifications() async {
        // Check and send smart notifications
        await checkAndSendSmartNotifications()
        
        // Update notification preferences if needed
        await updateNotificationPreferences()
        
        // Update background refresh status
        await MainActor.run {
            self.lastBackgroundRefresh = Date()
            self.backgroundRefreshCount += 1
        }
    }
    
    // MARK: - Screen Time Monitoring
    private func getCurrentScreenTime() async -> TimeInterval {
        // Get current screen time from Screen Time API or Core Data
        // This would integrate with the ScreenTimeService
        return TimeInterval.random(in: 2 * 3600...6 * 3600) // Mock implementation
    }
    
    private func getDailyScreenTimeGoal() -> TimeInterval {
        // Get from Core Data or UserDefaults
        return 4 * 3600 // Default: 4 hours
    }
    
    private func updateScreenTimeData(_ screenTime: TimeInterval) async {
        // Update Core Data with current screen time
        // This would integrate with the DataManager
        print("Updating screen time data: \(screenTime)")
    }
    
    private func sendScreenTimeAlert(threshold: Int, current: TimeInterval, goal: TimeInterval) async {
        // Send notification based on screen time threshold
        let percentage = Int((current / goal) * 100)
        
        await notificationService.sendImmediateNotification(
            title: "Ekran Süresi Uyarısı ⚠️",
            body: "Günlük hedefinizin %\(threshold)'ine ulaştınız (%\(percentage))",
            category: "SCREEN_TIME_ALERT"
        )
    }
    
    // MARK: - Data Management
    private func updateLocalAnalytics() async {
        // Update local analytics based on recent data
        // This would integrate with the DataManager
        print("Updating local analytics")
    }
    
    private func checkAndSendSmartNotifications() async {
        // Check various conditions and send appropriate notifications
        
        // Check streak maintenance
        if await shouldSendStreakReminder() {
            await notificationService.sendImmediateNotification(
                title: "Seri Koruma Zamanı! 🔥",
                body: "Bugün bir aktivite yaparak serinizi koruyun",
                category: "SCREEN_TIME_ALERT"
            )
        }
        
        // Check goal progress
        if await shouldSendGoalProgressUpdate() {
            await notificationService.sendImmediateNotification(
                title: "Hedef İlerlemesi 📊",
                body: "Hedeflerinize yaklaşıyorsunuz!",
                category: "SCREEN_TIME_ALERT"
            )
        }
        
        // Check mindful pause reminders
        if await shouldSendMindfulPauseReminder() {
            await notificationService.sendImmediateNotification(
                title: "Mindful Duraklama Zamanı 🧘‍♀️",
                body: "Ekranınızdan uzaklaşın ve birkaç dakika nefes alın",
                category: "MINDFUL_PAUSE"
            )
        }
    }
    
    private func shouldSendStreakReminder() async -> Bool {
        // Check if user has an active streak and needs a reminder
        // This would integrate with Core Data
        return Bool.random() // Mock implementation
    }
    
    private func shouldSendGoalProgressUpdate() async -> Bool {
        // Check if user has made progress on goals
        // This would integrate with Core Data
        return Bool.random() // Mock implementation
    }
    
    private func shouldSendMindfulPauseReminder() async -> Bool {
        // Check if it's time for a mindful pause reminder
        // This would integrate with user preferences and patterns
        return Bool.random() // Mock implementation
    }
    
    private func updateNotificationPreferences() async {
        // Update notification preferences based on user behavior
        // This would integrate with the NotificationService
        print("Updating notification preferences")
    }
    
    // MARK: - Background Refresh Status
    private func checkBackgroundRefreshStatus() {
        isBackgroundRefreshEnabled = UIApplication.shared.backgroundRefreshStatus == .available
        
        // Listen for background refresh status changes
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.checkBackgroundRefreshStatus()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    func enableBackgroundRefresh() {
        // Enable background app refresh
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
        
        // Schedule background tasks
        scheduleBackgroundTasks()
        
        isBackgroundRefreshEnabled = true
    }
    
    func disableBackgroundRefresh() {
        // Disable background app refresh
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
        
        // Cancel scheduled background tasks
        BGTaskScheduler.shared.cancelAllTaskRequests()
        
        isBackgroundRefreshEnabled = false
    }
    
    func refreshBackgroundTasks() {
        // Refresh all background tasks
        scheduleBackgroundTasks()
    }
    
    // MARK: - App Lifecycle Integration
    func applicationDidEnterBackground() {
        // App entered background, ensure background tasks are scheduled
        scheduleBackgroundTasks()
    }
    
    func applicationWillEnterForeground() {
        // App will enter foreground, check background task status
        checkBackgroundRefreshStatus()
    }
    
    func applicationDidBecomeActive() {
        // App became active, update last refresh time
        lastBackgroundRefresh = Date()
    }
}

// NotificationService'e ait async bildirim fonksiyonu artık kendi dosyasında tanımlı.
