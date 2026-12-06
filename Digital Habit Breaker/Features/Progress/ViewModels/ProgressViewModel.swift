import Foundation
import Combine
import CoreData
import SwiftUI

@MainActor
class ProgressViewModel: ObservableObject {
    @Published var selectedTimeframe: ProgressTimeframe = .weekly
    @Published var isLoading = false
    @Published var showingGoalEditor = false
    @Published var showingAchievement = false
    @Published var showingReflection = false
    
    // Goals
    @Published var currentGoals: [ProgressGoal] = []
    @Published var completedGoals: [ProgressGoal] = []
    
    // Achievements
    @Published var unlockedAchievements: [Achievement] = []
    @Published var lockedAchievements: [Achievement] = []
    @Published var recentAchievement: Achievement?
    
    // Streaks
    @Published var currentStreak = 0
    @Published var longestStreak = 0
    @Published var weeklyStreak = 0
    
    // Progress rings
    @Published var screenTimeProgress: Double = 0
    @Published var mindfulPauseProgress: Double = 0
    @Published var alternativeActivityProgress: Double = 0
    
    // Mood tracking
    @Published var weeklyMood: [MoodEntry] = []
    @Published var averageMood: Double = 0
    
    // Weekly reflection
    @Published var weeklyReflection: WeeklyReflection?
    @Published var reflectionPrompts: [String] = []
    
    // Motivational messages
    @Published var currentMotivationalMessage = ""
    
    private var cancellables = Set<AnyCancellable>()
    private let dataManager = DataManager.shared
    
    init() {
        loadProgressData()
        setupMotivationalMessages()
        setupReflectionPrompts()
    }
    
    // MARK: - Goal Management
    func createGoal(title: String, description: String, target: Double, timeframe: GoalTimeframe, category: GoalCategory) {
        let goal = ProgressGoal(
            title: title,
            description: description,
            target: target,
            current: 0,
            timeframe: timeframe,
            category: category,
            createdAt: Date()
        )
        
        currentGoals.append(goal)
        saveGoals()
    }
    
    func updateGoalProgress(_ goal: ProgressGoal, progress: Double) {
        if let index = currentGoals.firstIndex(where: { $0.id == goal.id }) {
            currentGoals[index].current = progress
            
            if currentGoals[index].isCompleted {
                completeGoal(currentGoals[index])
            }
        }
        
        saveGoals()
        updateProgressRings()
    }
    
    private func completeGoal(_ goal: ProgressGoal) {
        if let index = currentGoals.firstIndex(where: { $0.id == goal.id }) {
            let completedGoal = currentGoals.remove(at: index)
            completedGoals.append(completedGoal)
            
            // Check for achievements
            checkGoalAchievements()
            
            // Show completion notification
            withAnimation(.easeInOut(duration: 0.5)) {
                showingAchievement = true
            }
        }
    }
    
    private func saveGoals() {
        // Save to Core Data
        // Implementation will be added when Core Data models are created
    }
    
    // MARK: - Achievement System
    private func checkGoalAchievements() {
        let totalCompleted = completedGoals.count
        
        // First Goal Achievement
        if totalCompleted == 1 && !unlockedAchievements.contains(where: { $0.id == "first_goal" }) {
            unlockAchievement(Achievement(
                id: "first_goal",
                title: "İlk Adım",
                description: "İlk hedefinizi tamamladınız!",
                icon: "star.fill",
                category: .goals,
                rarity: .common
            ))
        }
        
        // Goal Master Achievement
        if totalCompleted >= 10 && !unlockedAchievements.contains(where: { $0.id == "goal_master" }) {
            unlockAchievement(Achievement(
                id: "goal_master",
                title: "Hedef Ustası",
                description: "10 hedefi tamamladınız!",
                icon: "trophy.fill",
                category: .goals,
                rarity: .rare
            ))
        }
        
        // Streak Achievements
        if currentStreak >= 7 && !unlockedAchievements.contains(where: { $0.id == "week_warrior" }) {
            unlockAchievement(Achievement(
                id: "week_warrior",
                title: "Hafta Savaşçısı",
                description: "7 günlük seri elde ettiniz!",
                icon: "flame.fill",
                category: .streaks,
                rarity: .uncommon
            ))
        }
        
        if currentStreak >= 30 && !unlockedAchievements.contains(where: { $0.id == "month_master" }) {
            unlockAchievement(Achievement(
                id: "month_master",
                title: "Ay Ustası",
                description: "30 günlük seri elde ettiniz!",
                icon: "crown.fill",
                category: .streaks,
                rarity: .epic
            ))
        }
    }
    
    private func unlockAchievement(_ achievement: Achievement) {
        unlockedAchievements.append(achievement)
        recentAchievement = achievement
        
        // Show achievement notification
        withAnimation(.easeInOut(duration: 0.5)) {
            showingAchievement = true
        }
        
        // Save to Core Data
        saveAchievements()
    }
    
    private func saveAchievements() {
        // Save to Core Data
        // Implementation will be added when Core Data models are created
    }
    
    // MARK: - Streak Management
    func updateStreak() {
        let calendar = Calendar.current
        let today = Date()
        
        // Check if user completed any activity today
        let hasActivityToday = checkTodayActivity()
        
        if hasActivityToday {
            if currentStreak == 0 {
                currentStreak = 1
            } else {
                currentStreak += 1
            }
            
            if currentStreak > longestStreak {
                longestStreak = currentStreak
            }
        } else {
            // Reset streak if no activity today
            currentStreak = 0
        }
        
        // Update weekly streak
        updateWeeklyStreak()
        
        saveStreaks()
    }
    
    private func checkTodayActivity() -> Bool {
        // Check if user completed any mindful pause or alternative activity today
        // This will be implemented with Core Data integration
        return true // Mock implementation
    }
    
    private func updateWeeklyStreak() {
        // Count days with activity in the last week
        var weeklyCount = 0
        for dayOffset in 0..<7 {
            let date = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date()) ?? Date()
            if checkActivityForDate(date) {
                weeklyCount += 1
            }
        }
        
        weeklyStreak = weeklyCount
    }
    
    private func checkActivityForDate(_ date: Date) -> Bool {
        // Check if user had activity on specific date
        // This will be implemented with Core Data integration
        return Bool.random() // Mock implementation
    }
    
    private func saveStreaks() {
        // Save to Core Data
        // Implementation will be added when Core Data models are created
    }
    
    // MARK: - Progress Rings
    private func updateProgressRings() {
        // Screen Time Progress (based on daily goal)
        let screenTimeGoal = currentGoals.first { $0.category == .screenTime }?.target ?? 4 * 3600
        let currentScreenTime = getCurrentScreenTime()
        screenTimeProgress = min(currentScreenTime / screenTimeGoal, 1.0)
        
        // Mindful Pause Progress (based on daily target)
        let pauseGoal = currentGoals.first { $0.category == .mindfulPause }?.target ?? 3
        let currentPauses = getCurrentMindfulPauses()
        mindfulPauseProgress = min(Double(currentPauses) / pauseGoal, 1.0)
        
        // Alternative Activity Progress (based on daily target)
        let activityGoal = currentGoals.first { $0.category == .alternativeActivity }?.target ?? 2
        let currentActivities = getCurrentAlternativeActivities()
        alternativeActivityProgress = min(Double(currentActivities) / activityGoal, 1.0)
    }
    
    private func getCurrentScreenTime() -> TimeInterval {
        // Get current day's screen time
        // This will be implemented with Core Data integration
        return TimeInterval.random(in: 2 * 3600...6 * 3600) // Mock implementation
    }
    
    private func getCurrentMindfulPauses() -> Int {
        // Get current day's mindful pause count
        // This will be implemented with Core Data integration
        return Int.random(in: 0...5) // Mock implementation
    }
    
    private func getCurrentAlternativeActivities() -> Int {
        // Get current day's alternative activity count
        // This will be implemented with Core Data integration
        return Int.random(in: 0...3) // Mock implementation
    }
    
    // MARK: - Mood Tracking
    func addMoodEntry(mood: MoodLevel, notes: String = "") {
        let entry = MoodEntry(
            mood: mood,
            notes: notes,
            timestamp: Date()
        )
        
        weeklyMood.append(entry)
        updateAverageMood()
        saveMoodData()
    }
    
    private func updateAverageMood() {
        guard !weeklyMood.isEmpty else {
            averageMood = 0
            return
        }
        
        let totalMood = weeklyMood.reduce(0) { $0 + $1.mood.rawValue }
        averageMood = Double(totalMood) / Double(weeklyMood.count)
    }
    
    private func saveMoodData() {
        // Save to Core Data
        // Implementation will be added when Core Data models are created
    }
    
    // MARK: - Weekly Reflection
    func createWeeklyReflection() {
        let reflection = WeeklyReflection(
            weekStart: getWeekStartDate(),
            mood: averageMood,
            goalsCompleted: completedGoals.filter { isInCurrentWeek($0.createdAt) }.count,
            streak: currentStreak,
            notes: "",
            createdAt: Date()
        )
        
        weeklyReflection = reflection
        showingReflection = true
    }
    
    private func getWeekStartDate() -> Date {
        let calendar = Calendar.current
        let today = Date()
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        return weekStart
    }
    
    func isInCurrentWeek(_ date: Date) -> Bool {
        let calendar = Calendar.current
        let today = Date()
        let weekStart = getWeekStartDate()
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? today
        
        return date >= weekStart && date < weekEnd
    }
    
    // MARK: - Motivational Messages
    private func setupMotivationalMessages() {
        let messages = [
            "Her gün yeni bir başlangıç! 🌅",
            "Küçük adımlar büyük değişimler yaratır! 🚀",
            "Bugün ekran sürenizi azaltmak için harika bir gün! 💪",
            "Mindful duraklamalar zihninizi temizler! 🧘‍♀️",
            "Alternatif aktiviteler hayatınızı zenginleştirir! 🌟",
            "Hedeflerinize odaklanın, başarı gelecek! 🎯",
            "Her başarı bir sonraki hedefin temelidir! 🏆",
            "Bugün dünkü sizden daha iyi olun! ✨"
        ]
        
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        currentMotivationalMessage = messages[dayOfYear % messages.count]
    }
    
    private func setupReflectionPrompts() {
        reflectionPrompts = [
            "Bu hafta ekran sürenizi nasıl yönettiniz?",
            "Hangi alternatif aktiviteleri en çok sevdiniz?",
            "Mindful duraklamalar size nasıl yardımcı oldu?",
            "Bu hafta en büyük zorluk neydi?",
            "Gelecek hafta için hangi hedefleri belirlemek istiyorsunuz?",
            "Bu hafta kendinizi nasıl hissettiniz?",
            "Hangi alışkanlıkları geliştirmek istiyorsunuz?",
            "Bu hafta en gurur duyduğunuz an neydi?"
        ]
    }
    
    // MARK: - Data Loading
    func loadProgressData() {
        isLoading = true
        
        // Load mock data for now
        loadMockData()
        
        // Update progress rings
        updateProgressRings()
        
        isLoading = false
    }
    
    func loadMockData() {
        // Mock goals
        currentGoals = [
            ProgressGoal(title: "Günlük Ekran Süresi", description: "4 saat altında tutun", target: 4 * 3600, current: 2.5 * 3600, timeframe: .daily, category: .screenTime, createdAt: Date()),
            ProgressGoal(title: "Mindful Duraklama", description: "Günde 3 kez yapın", target: 3, current: 2, timeframe: .daily, category: .mindfulPause, createdAt: Date()),
            ProgressGoal(title: "Alternatif Aktivite", description: "Günde 2 aktivite yapın", target: 2, current: 1, timeframe: .daily, category: .alternativeActivity, createdAt: Date())
        ]
        
        // Mock achievements
        unlockedAchievements = [
            Achievement(id: "first_goal", title: "İlk Adım", description: "İlk hedefinizi tamamladınız!", icon: "star.fill", category: .goals, rarity: .common),
            Achievement(id: "week_warrior", title: "Hafta Savaşçısı", description: "7 günlük seri elde ettiniz!", icon: "flame.fill", category: .streaks, rarity: .uncommon)
        ]
        
        lockedAchievements = [
            Achievement(id: "goal_master", title: "Hedef Ustası", description: "10 hedefi tamamladınız!", icon: "trophy.fill", category: .goals, rarity: .rare),
            Achievement(id: "month_master", title: "Ay Ustası", description: "30 günlük seri elde ettiniz!", icon: "crown.fill", category: .streaks, rarity: .epic)
        ]
        
        // Mock streaks
        currentStreak = 5
        longestStreak = 12
        weeklyStreak = 6
        
        // Mock mood data
        weeklyMood = [
            MoodEntry(mood: .happy, notes: "Harika bir gün!", timestamp: Date().addingTimeInterval(-86400)),
            MoodEntry(mood: .content, notes: "Sakin ve huzurlu", timestamp: Date().addingTimeInterval(-172800)),
            MoodEntry(mood: .neutral, notes: "Normal bir gün", timestamp: Date().addingTimeInterval(-259200))
        ]
        updateAverageMood()
    }
    
    func calculateWeeklyProgress() -> Double {
        // Haftalık hedef ilerlemesi hesapla
        let weekStart = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let weekEnd = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.end ?? Date()
        
        let weeklyGoals = currentGoals.filter { goal in
            let startDate = goal.createdAt
            return startDate >= weekStart && startDate <= weekEnd
        }
        
        let completedGoals = weeklyGoals.filter { $0.isCompleted }
        return weeklyGoals.isEmpty ? 0.0 : Double(completedGoals.count) / Double(weeklyGoals.count)
    }
    
    func calculateMonthlyProgress() -> Double {
        // Aylık hedef ilerlemesi hesapla
        let monthStart = Calendar.current.dateInterval(of: .month, for: Date())?.start ?? Date()
        let monthEnd = Calendar.current.dateInterval(of: .month, for: Date())?.end ?? Date()
        
        let monthlyGoals = currentGoals.filter { goal in
            let startDate = goal.createdAt
            return startDate >= monthStart && startDate <= monthEnd
        }
        
        let completedGoals = monthlyGoals.filter { $0.isCompleted }
        return monthlyGoals.isEmpty ? 0.0 : Double(completedGoals.count) / Double(monthlyGoals.count)
    }
}

// MARK: - Models
enum ProgressTimeframe: String, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    
    var displayName: String {
        switch self {
        case .daily: return "Günlük"
        case .weekly: return "Haftalık"
        case .monthly: return "Aylık"
        }
    }
}

enum GoalTimeframe: String, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    
    var displayName: String {
        switch self {
        case .daily: return "Günlük"
        case .weekly: return "Haftalık"
        case .monthly: return "Aylık"
        }
    }
}

enum GoalCategory: String, CaseIterable {
    case screenTime = "screenTime"
    case mindfulPause = "mindfulPause"
    case alternativeActivity = "alternativeActivity"
    case productivity = "productivity"
    
    var displayName: String {
        switch self {
        case .screenTime: return "Ekran Süresi"
        case .mindfulPause: return "Mindful Duraklama"
        case .alternativeActivity: return "Alternatif Aktivite"
        case .productivity: return "Üretkenlik"
        }
    }
    
    var icon: String {
        switch self {
        case .screenTime: return "iphone"
        case .mindfulPause: return "pause.circle"
        case .alternativeActivity: return "leaf"
        case .productivity: return "brain.head.profile"
        }
    }
}

struct ProgressGoal: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let target: Double
    var current: Double
    let timeframe: GoalTimeframe
    let category: GoalCategory
    let createdAt: Date
    
    var progress: Double {
        guard target > 0 else { return 0 }
        return min(current / target, 1.0)
    }
    
    var isCompleted: Bool {
        return current >= target
    }
    
    var formattedTarget: String {
        switch category {
        case .screenTime:
            let hours = Int(target) / 3600
            let minutes = Int(target) % 3600 / 60
            return "\(hours)sa \(minutes)dk"
        default:
            return "\(Int(target))"
        }
    }
    
    var formattedCurrent: String {
        switch category {
        case .screenTime:
            let hours = Int(current) / 3600
            let minutes = Int(current) % 3600 / 60
            return "\(hours)sa \(minutes)dk"
        default:
            return "\(Int(current))"
        }
    }
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let category: AchievementCategory
    let rarity: AchievementRarity
    
    var rarityColor: Color {
        switch rarity {
        case .common: return AppColors.success
        case .uncommon: return AppColors.primary
        case .rare: return AppColors.warning
        case .epic: return AppColors.primary
        case .legendary: return AppColors.warning
        }
    }
}

enum AchievementCategory: String, CaseIterable {
    case goals = "goals"
    case streaks = "streaks"
    case activities = "activities"
    case milestones = "milestones"
    
    var displayName: String {
        switch self {
        case .goals: return "Hedefler"
        case .streaks: return "Seriler"
        case .activities: return "Aktiviteler"
        case .milestones: return "Kilometre Taşları"
        }
    }
}

enum AchievementRarity: String, CaseIterable {
    case common = "common"
    case uncommon = "uncommon"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
    
    var displayName: String {
        switch self {
        case .common: return "Yaygın"
        case .uncommon: return "Nadir"
        case .rare: return "Çok Nadir"
        case .epic: return "Efsanevi"
        case .legendary: return "Efsanevi+"
        }
    }
}

enum MoodLevel: Int, CaseIterable {
    case verySad = 1
    case sad = 2
    case neutral = 3
    case content = 4
    case happy = 5
    
    var emoji: String {
        switch self {
        case .verySad: return "😢"
        case .sad: return "😔"
        case .neutral: return "😐"
        case .content: return "😊"
        case .happy: return "😄"
        }
    }
    
    var description: String {
        switch self {
        case .verySad: return "Çok Üzgün"
        case .sad: return "Üzgün"
        case .neutral: return "Nötr"
        case .content: return "Memnun"
        case .happy: return "Mutlu"
        }
    }
}

struct MoodEntry: Identifiable {
    let id = UUID()
    let mood: MoodLevel
    let notes: String
    let timestamp: Date
}

struct WeeklyReflection: Identifiable {
    let id = UUID()
    let weekStart: Date
    let mood: Double
    let goalsCompleted: Int
    let streak: Int
    var notes: String
    let createdAt: Date
}
