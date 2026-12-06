import Foundation
import Combine
import CoreData
import SwiftUI

@MainActor
class TodayViewModel: ObservableObject {
    @Published var screenTime: TimeInterval = 0
    @Published var dailyGoal: TimeInterval = 4 * 3600 // 4 hours default
    @Published var shouldShowPause: Bool = false
    @Published var lastPauseTime: Date?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var mostUsedApps: [AppUsage] = []
    @Published var tipOfTheDay: String = ""
    @Published var currentHour: Int = Calendar.current.component(.hour, from: Date())
    
    private var cancellables = Set<AnyCancellable>()
    let screenTimeService = ScreenTimeService()
    private let mockDataService = MockDataService()
    private let dataManager = DataManager.shared
    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    
    init() {
        setupBindings()
        loadTodayData()
        setupTimer()
        loadTipOfTheDay()
        loadUserGoals()
    }
    
    private func setupBindings() {
        // Screen Time Service bindings
        screenTimeService.$dailyScreenTime
            .assign(to: \.screenTime, on: self)
            .store(in: &cancellables)
        
        screenTimeService.$appUsageData
            .map { $0.sorted { $0.usageTime > $1.usageTime }.prefix(5) }
            .map { Array($0) }
            .assign(to: \.mostUsedApps, on: self)
            .store(in: &cancellables)
        
        screenTimeService.$errorMessage
            .assign(to: \.errorMessage, on: self)
            .store(in: &cancellables)
        
        // Mock data service bindings (simulator için)
        #if targetEnvironment(simulator)
        mockDataService.$mockScreenTimeData
            .sink { [weak self] data in
                guard let todayData = data.first else { return }
                self?.screenTime = todayData.totalTime
            }
            .store(in: &cancellables)
        
        mockDataService.$mockAppUsageData
            .map { $0.sorted { $0.usageTime > $1.usageTime }.prefix(5) }
            .map { Array($0) }
            .assign(to: \.mostUsedApps, on: self)
            .store(in: &cancellables)
        #endif
    }
    
    private func setupTimer() {
        timer
            .sink { [weak self] _ in
                self?.updateCurrentHour()
                self?.refreshScreenTime()
            }
            .store(in: &cancellables)
    }
    
    private func updateCurrentHour() {
        currentHour = Calendar.current.component(.hour, from: Date())
    }
    
    private func loadTodayData() {
        isLoading = true
        
        Task {
            await screenTimeService.fetchDailyScreenTime()
            
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    private func loadUserGoals() {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserGoals")
        if let goals = try? dataManager.viewContext.fetch(request).first {
            dailyGoal = goals.value(forKey: "dailyLimit") as? TimeInterval ?? 4 * 3600
        } else {
            // Default goals oluştur
            dataManager.upsertUserGoals(dailyLimit: 4 * 3600, weeklyTarget: 20 * 3600, customGoal: "Akşam 21:00 sonrası sosyal medya yok")
        }
    }
    
    private func loadTipOfTheDay() {
        let tips = [
            "Her 20 dakikada bir 20 saniye uzaklara bakın",
            "Telefonunuzu yatak odasında şarj etmeyin",
            "Sosyal medya kullanımınızı günde 30 dakika ile sınırlayın",
            "Uygulama bildirimlerini kapatın",
            "Ekran parlaklığını azaltın",
            "Mavi ışık filtresini kullanın",
            "Her saat başı 5 dakika mola verin",
            "Telefonunuzu sessize alın"
        ]
        
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        tipOfTheDay = tips[dayOfYear % tips.count]
    }
    
    func triggerMindfulPause() {
        shouldShowPause = true
        lastPauseTime = Date()
        
        // Core Data'ya kaydet
        dataManager.createMindfulPause(
            triggerTime: Date(),
            duration: 300, // 5 dakika
            completed: false
        )
    }
    
    func refreshData() {
        loadTodayData()
        
        #if targetEnvironment(simulator)
        mockDataService.refreshMockData()
        #endif
    }
    
    private func refreshScreenTime() {
        Task {
            await screenTimeService.fetchDailyScreenTime()
        }
    }
    
    func requestScreenTimePermission() {
        Task {
            await screenTimeService.requestAuthorization()
        }
    }
    
    func updateDailyGoal(_ newGoal: TimeInterval) {
        dailyGoal = newGoal
        dataManager.upsertUserGoals(dailyLimit: newGoal, weeklyTarget: newGoal * 7, customGoal: nil)
    }
    
    // MARK: - Computed Properties
    var screenTimePercentage: Double {
        guard dailyGoal > 0 else { return 0 }
        return min(screenTime / dailyGoal, 1.0)
    }
    
    var isOverDailyGoal: Bool {
        return screenTime > dailyGoal
    }
    
    var formattedScreenTime: String {
        let hours = Int(screenTime) / 3600
        let minutes = Int(screenTime) % 3600 / 60
        return "\(hours)sa \(minutes)dk"
    }
    
    var formattedDailyGoal: String {
        let hours = Int(dailyGoal) / 3600
        let minutes = Int(dailyGoal) % 3600 / 60
        return "\(hours)sa \(minutes)dk"
    }
    
    var remainingTime: TimeInterval {
        return max(0, dailyGoal - screenTime)
    }
    
    var formattedRemainingTime: String {
        let hours = Int(remainingTime) / 3600
        let minutes = Int(remainingTime) % 3600 / 60
        return "\(hours)sa \(minutes)dk"
    }
    
    var progressColor: Color {
        if screenTimePercentage >= 0.8 {
            return AppColors.warning
        } else if screenTimePercentage >= 0.6 {
            return AppColors.primary
        } else {
            return AppColors.success
        }
    }
    
    var greetingMessage: String {
        switch currentHour {
        case 6..<12:
            return "Günaydın! Bugün ekran sürenizi kontrol altında tutmaya hazır mısınız?"
        case 12..<17:
            return "Merhaba! Öğleden sonra ekran sürenizi nasıl gidiyor?"
        case 17..<21:
            return "İyi akşamlar! Günün sonuna yaklaşırken ekran sürenizi gözden geçirin"
        default:
            return "İyi geceler! Yatmadan önce ekran sürenizi kontrol edin"
        }
    }
}
