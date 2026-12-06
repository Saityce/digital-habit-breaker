import Foundation

struct AppConstants {
    // Animation durations
    static let standardAnimation: Double = 0.3
    static let slowAnimation: Double = 0.5
    
    // Spacing
    static let smallSpacing: CGFloat = 8
    static let standardSpacing: CGFloat = 16
    static let largeSpacing: CGFloat = 24
    
    // Corner radius
    static let smallCornerRadius: CGFloat = 8
    static let standardCornerRadius: CGFloat = 16
    static let largeCornerRadius: CGFloat = 24
    
    // Shadow
    static let standardShadowRadius: CGFloat = 8
    static let standardShadowOpacity: Double = 0.1
    
    // Screen time defaults
    static let defaultDailyGoal: TimeInterval = 4 * 3600 // 4 hours
    static let maxDailyGoal: TimeInterval = 12 * 3600 // 12 hours
    
    // Mindful pause
    static let defaultPauseDuration: TimeInterval = 300 // 5 minutes
    static let recommendedPauseCount: Int = 3
}
