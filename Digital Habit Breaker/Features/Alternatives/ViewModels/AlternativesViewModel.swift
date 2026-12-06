import Foundation
import Combine
import CoreData
import SwiftUI

@MainActor
class AlternativesViewModel: ObservableObject {
    @Published var selectedCategory: ActivityCategory = .quick
    @Published var activities: [AlternativeActivity] = []
    @Published var completedActivities: [CompletedActivity] = []
    @Published var dailyChallenge: DailyChallenge?
    @Published var isLoading = false
    @Published var showingCompletion = false
    @Published var selectedActivity: AlternativeActivity?
    
    // Analytics
    @Published var totalCompletions = 0
    @Published var weeklyStreak = 0
    @Published var favoriteCategory = ""
    @Published var averageRating = 0.0
    
    private var cancellables = Set<AnyCancellable>()
    private let dataManager = DataManager.shared
    
    init() {
        loadActivities()
        // Core Data sorgularını kaldır, sadece temel veri yükle
        // loadCompletedActivities()
        // generateDailyChallenge()
        // loadAnalytics()
    }
    
    // MARK: - Activity Management
    func loadActivities() {
        activities = AlternativeActivityDatabase.allActivities
    }
    
    func getActivities(for category: ActivityCategory) -> [AlternativeActivity] {
        return activities.filter { $0.category == category }
    }
    
    func getRandomActivity(for category: ActivityCategory) -> AlternativeActivity? {
        let categoryActivities = getActivities(for: category)
        return categoryActivities.randomElement()
    }
    
    func getRandomActivity() -> AlternativeActivity? {
        return activities.randomElement()
    }
    
    // MARK: - Completion Tracking
    func completeActivity(_ activity: AlternativeActivity, rating: Int, notes: String = "") {
        let completedActivity = CompletedActivity(
            activityId: activity.id,
            activityName: activity.name,
            category: activity.category,
            duration: activity.estimatedDuration,
            rating: rating,
            notes: notes,
            completedAt: Date()
        )
        
        completedActivities.append(completedActivity)
        
        // Save to Core Data
        dataManager.createCompletedActivity(
            activityId: activity.id,
            activityName: activity.name,
            category: activity.category.rawValue,
            duration: activity.estimatedDuration,
            rating: rating,
            notes: notes,
            completedAt: Date()
        )
        
        // Update analytics
        updateAnalytics()
        
        // Check daily challenge completion
        checkDailyChallengeCompletion(activity)
    }
    
    func loadCompletedActivities() {
        // Simülatörde Core Data sorgusu yapma, sadece boş array ile başlat
        #if targetEnvironment(simulator)
        completedActivities = []
        #else
        let request = NSFetchRequest<NSManagedObject>(entityName: "CompletedActivity")
        if let activities = try? dataManager.viewContext.fetch(request) {
            completedActivities = activities.map { obj in
                CompletedActivity(
                    activityId: obj.value(forKey: "activityId") as? String ?? "",
                    activityName: obj.value(forKey: "activityName") as? String ?? "",
                    category: ActivityCategory(rawValue: obj.value(forKey: "category") as? String ?? "") ?? .quick,
                    duration: obj.value(forKey: "duration") as? TimeInterval ?? 0,
                    rating: obj.value(forKey: "rating") as? Int ?? 0,
                    notes: obj.value(forKey: "notes") as? String ?? "",
                    completedAt: obj.value(forKey: "completedAt") as? Date ?? Date()
                )
            }
        }
        #endif
    }
    
    // MARK: - Daily Challenge
    func generateDailyChallenge() {
        let calendar = Calendar.current
        let today = Date()
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: today) ?? 1
        
        let challenges = [
            DailyChallenge(
                title: "Sabah Ritüeli",
                description: "Güne başlarken ilk 30 dakika ekran kullanmayın",
                category: .morning,
                difficulty: .easy,
                reward: "Gün boyu daha iyi odaklanma"
            ),
            DailyChallenge(
                title: "Sosyal Medya Detoksu",
                description: "Bugün sosyal medya uygulamalarını sadece 30 dakika kullanın",
                category: .social,
                difficulty: .medium,
                reward: "Daha fazla üretken zaman"
            ),
            DailyChallenge(
                title: "Akşam Sakinliği",
                description: "Yatmadan 1 saat önce tüm ekranları kapatın",
                category: .evening,
                difficulty: .hard,
                reward: "Daha iyi uyku kalitesi"
            ),
            DailyChallenge(
                title: "Fiziksel Aktivite",
                description: "Bugün en az 20 dakika fiziksel aktivite yapın",
                category: .physical,
                difficulty: .medium,
                reward: "Artırılmış enerji seviyesi"
            ),
            DailyChallenge(
                title: "Mindful Mola",
                description: "Her 2 saatte bir 5 dakika ekran dışı mola verin",
                category: .mindfulness,
                difficulty: .hard,
                reward: "Azaltılmış göz yorgunluğu"
            )
        ]
        
        dailyChallenge = challenges[dayOfYear % challenges.count]
    }
    
    private func checkDailyChallengeCompletion(_ activity: AlternativeActivity) {
        guard let challenge = dailyChallenge else { return }
        
        // Check if activity matches challenge category
        if activity.category == challenge.category {
            // Challenge completed logic
            withAnimation(.easeInOut(duration: 0.5)) {
                showingCompletion = true
            }
        }
    }
    
    // MARK: - Analytics
    func updateAnalytics() {
        #if targetEnvironment(simulator)
        // Simülatörde mock veri kullan
        totalCompletions = 0
        weeklyStreak = 0
        favoriteCategory = "Fiziksel"
        averageRating = 0.0
        #else
        totalCompletions = completedActivities.count
        
        // Calculate weekly streak
        let calendar = Calendar.current
        let today = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        
        let recentCompletions = completedActivities.filter { $0.completedAt >= weekAgo }
        weeklyStreak = recentCompletions.count
        
        // Find favorite category
        let categoryCounts = Dictionary(grouping: completedActivities, by: { $0.category })
            .mapValues { $0.count }
        
        if let favorite = categoryCounts.max(by: { $0.value < $1.value }) {
            favoriteCategory = favorite.key.displayName
        }
        
        // Calculate average rating
        let totalRating = completedActivities.reduce(0) { $0 + $1.rating }
        averageRating = completedActivities.isEmpty ? 0 : Double(totalRating) / Double(completedActivities.count)
        #endif
    }
    
    func loadAnalytics() {
        updateAnalytics()
    }
    
    // MARK: - Personalization
    func getPersonalizedActivities() -> [AlternativeActivity] {
        // Return activities based on user preferences and history
        let userPreferences = getUserPreferences()
        
        return activities.filter { activity in
            // Filter by user rating preference
            if userPreferences.preferHighRated && activity.averageRating < 4.0 {
                return false
            }
            
            // Filter by category preference
            if userPreferences.preferredCategories.contains(activity.category) {
                return true
            }
            
            // Filter by duration preference
            if userPreferences.preferredDuration == .short && activity.estimatedDuration > 300 {
                return false
            }
            
            if userPreferences.preferredDuration == .long && activity.estimatedDuration < 900 {
                return false
            }
            
            return true
        }
    }
    
    private func getUserPreferences() -> UserPreferences {
        // Mock user preferences - gerçek uygulamada UserDefaults'dan yüklenecek
        return UserPreferences(
            preferHighRated: true,
            preferredCategories: [.physical, .mindfulness],
            preferredDuration: .medium
        )
    }
    
    // MARK: - Activity Rating
    func updateActivityRating(_ activity: AlternativeActivity, newRating: Int) {
        if let index = activities.firstIndex(where: { $0.id == activity.id }) {
            activities[index].updateRating(newRating)
        }
    }
    
    func getActivityStatistics(for activity: AlternativeActivity) -> ActivityStatistics {
        let completions = completedActivities.filter { $0.activityId == activity.id }
        let totalCompletions = completions.count
        let averageRating = completions.isEmpty ? 0 : Double(completions.reduce(0) { $0 + $1.rating }) / Double(totalCompletions)
        let lastCompleted = completions.max(by: { $0.completedAt < $1.completedAt })?.completedAt
        
        return ActivityStatistics(
            totalCompletions: totalCompletions,
            averageRating: averageRating,
            lastCompleted: lastCompleted,
            weeklyCompletions: getWeeklyCompletions(for: activity.id)
        )
    }
    
    private func getWeeklyCompletions(for activityId: String) -> Int {
        let calendar = Calendar.current
        let today = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        
        return completedActivities.filter { 
            $0.activityId == activityId && $0.completedAt >= weekAgo 
        }.count
    }
}

// MARK: - Models
enum ActivityCategory: String, CaseIterable {
    case quick = "quick"
    case longer = "longer"
    case morning = "morning"
    case evening = "evening"
    case physical = "physical"
    case mindfulness = "mindfulness"
    case social = "social"
    case creative = "creative"
    
    var displayName: String {
        switch self {
        case .quick: return "Hızlı (2-5 dk)"
        case .longer: return "Uzun (15-30 dk)"
        case .morning: return "Sabah"
        case .evening: return "Akşam"
        case .physical: return "Fiziksel"
        case .mindfulness: return "Mindfulness"
        case .social: return "Sosyal"
        case .creative: return "Yaratıcı"
        }
    }
    
    var icon: String {
        switch self {
        case .quick: return "bolt.fill"
        case .longer: return "clock.fill"
        case .morning: return "sunrise.fill"
        case .evening: return "sunset.fill"
        case .physical: return "figure.walk"
        case .mindfulness: return "brain.head.profile"
        case .social: return "person.2.fill"
        case .creative: return "paintbrush.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .quick: return AppColors.success
        case .longer: return AppColors.primary
        case .morning: return AppColors.warning
        case .evening: return AppColors.primary
        case .physical: return AppColors.success
        case .mindfulness: return AppColors.warning
        case .social: return AppColors.primary
        case .creative: return AppColors.success
        }
    }
}

struct AlternativeActivity: Identifiable {
    let id: String
    let name: String
    let description: String
    let category: ActivityCategory
    let estimatedDuration: TimeInterval
    let difficulty: Difficulty
    let tags: [String]
    var averageRating: Double
    var totalRatings: Int
    
    var formattedDuration: String {
        let minutes = Int(estimatedDuration) / 60
        return "\(minutes) dakika"
    }
    
    mutating func updateRating(_ newRating: Int) {
        let totalRating = (averageRating * Double(totalRatings)) + Double(newRating)
        totalRatings += 1
        averageRating = totalRating / Double(totalRatings)
    }
}

enum Difficulty: String, CaseIterable {
    case easy = "Kolay"
    case medium = "Orta"
    case hard = "Zor"
    
    var color: Color {
        switch self {
        case .easy: return AppColors.success
        case .medium: return AppColors.warning
        case .hard: return AppColors.warning
        }
    }
}

struct CompletedActivity: Identifiable {
    let id = UUID()
    let activityId: String
    let activityName: String
    let category: ActivityCategory
    let duration: TimeInterval
    let rating: Int
    let notes: String
    let completedAt: Date
}

struct DailyChallenge: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let category: ActivityCategory
    let difficulty: Difficulty
    let reward: String
}

struct UserPreferences {
    let preferHighRated: Bool
    let preferredCategories: [ActivityCategory]
    let preferredDuration: DurationPreference
}

enum DurationPreference {
    case short
    case medium
    case long
}

struct ActivityStatistics {
    let totalCompletions: Int
    let averageRating: Double
    let lastCompleted: Date?
    let weeklyCompletions: Int
}
