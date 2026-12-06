import Foundation
import Combine
import CoreData
import SwiftUI

@MainActor
class PauseViewModel: ObservableObject {
    @Published var isActive = false
    @Published var currentPhase: BreathingPhase = .inhale
    @Published var timeRemaining: TimeInterval = 0
    @Published var totalTime: TimeInterval = 0
    @Published var progress: Double = 0
    @Published var sessionCompleted = false
    @Published var showingCelebration = false
    @Published var showingAlternatives = false
    
    // Breathing pattern settings
    @Published var inhaleTime: TimeInterval = 4
    @Published var holdTime: TimeInterval = 4
    @Published var exhaleTime: TimeInterval = 6
    @Published var cycles: Int = 5
    
    // Session analytics
    @Published var totalSessions = 0
    @Published var completedSessions = 0
    @Published var averageSessionTime: TimeInterval = 0
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    private let dataManager = DataManager.shared
    private let hapticFeedback = UIImpactFeedbackGenerator(style: .light)
    
    init() {
        loadBreathingSettings()
        loadSessionAnalytics()
    }
    
    // MARK: - Breathing Session Management
    func startSession() {
        isActive = true
        sessionCompleted = false
        currentPhase = .inhale
        totalTime = calculateTotalSessionTime()
        timeRemaining = totalTime
        progress = 0
        
        hapticFeedback.impactOccurred()
        startBreathingTimer()
    }
    
    func pauseSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
    }
    
    func resumeSession() {
        isActive = true
        startBreathingTimer()
    }
    
    func stopSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
        currentPhase = .inhale
        timeRemaining = 0
        progress = 0
    }
    
    func skipSession() {
        stopSession()
        showingAlternatives = true
    }
    
    private func startBreathingTimer() {
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateBreathingCycle()
            }
        }
    }
    
    private func updateBreathingCycle() {
        guard isActive else { return }
        
        timeRemaining -= 0.1
        progress = 1.0 - (timeRemaining / totalTime)
        
        if timeRemaining <= 0 {
            completeSession()
            return
        }
        
        updateBreathingPhase()
    }
    
    private func updateBreathingPhase() {
        let cycleTime = inhaleTime + holdTime + exhaleTime
        let currentCycleTime = timeRemaining.truncatingRemainder(dividingBy: cycleTime)
        
        if currentCycleTime > (inhaleTime + holdTime) {
            if currentPhase != .exhale {
                currentPhase = .exhale
                hapticFeedback.impactOccurred()
            }
        } else if currentCycleTime > inhaleTime {
            if currentPhase != .hold {
                currentPhase = .hold
                hapticFeedback.impactOccurred()
            }
        } else {
            if currentPhase != .inhale {
                currentPhase = .inhale
                hapticFeedback.impactOccurred()
            }
        }
    }
    
    private func completeSession() {
        isActive = false
        timer?.invalidate()
        timer = nil
        sessionCompleted = true
        showingCelebration = true
        
        // Save to Core Data
        dataManager.createMindfulPause(
            triggerTime: Date(),
            duration: totalTime,
            completed: true
        )
        
        // Update analytics
        updateSessionAnalytics()
        
        hapticFeedback.impactOccurred(intensity: 0.8)
    }
    
    private func calculateTotalSessionTime() -> TimeInterval {
        let cycleTime = inhaleTime + holdTime + exhaleTime
        return cycleTime * Double(cycles)
    }
    
    // MARK: - Settings Management
    func updateBreathingPattern(inhale: TimeInterval, hold: TimeInterval, exhale: TimeInterval, cycles: Int) {
        inhaleTime = inhale
        holdTime = hold
        exhaleTime = exhale
        self.cycles = cycles
        
        saveBreathingSettings()
    }
    
    private func loadBreathingSettings() {
        // Load from UserDefaults or Core Data
        let defaults = UserDefaults.standard
        inhaleTime = defaults.double(forKey: "inhale_time")
        holdTime = defaults.double(forKey: "hold_time")
        exhaleTime = defaults.double(forKey: "exhale_time")
        cycles = defaults.integer(forKey: "breathing_cycles")
        
        // Set defaults if not saved
        if inhaleTime == 0 { inhaleTime = 4 }
        if holdTime == 0 { holdTime = 4 }
        if exhaleTime == 0 { exhaleTime = 6 }
        if cycles == 0 { cycles = 5 }
    }
    
    private func saveBreathingSettings() {
        let defaults = UserDefaults.standard
        defaults.set(inhaleTime, forKey: "inhale_time")
        defaults.set(holdTime, forKey: "hold_time")
        defaults.set(exhaleTime, forKey: "exhale_time")
        defaults.set(cycles, forKey: "breathing_cycles")
    }
    
    // MARK: - Analytics
    private func loadSessionAnalytics() {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MindfulPause")
        request.predicate = NSPredicate(format: "completed == true")
        
        if let sessions = try? dataManager.viewContext.fetch(request) {
            totalSessions = sessions.count
            completedSessions = sessions.filter { $0.value(forKey: "completed") as? Bool == true }.count
            
            let totalDuration = sessions.reduce(0.0) { sum, session in
                sum + (session.value(forKey: "duration") as? TimeInterval ?? 0)
            }
            averageSessionTime = totalSessions > 0 ? totalDuration / Double(totalSessions) : 0
        }
    }
    
    private func updateSessionAnalytics() {
        totalSessions += 1
        completedSessions += 1
        
        // Recalculate average
        let request = NSFetchRequest<NSManagedObject>(entityName: "MindfulPause")
        request.predicate = NSPredicate(format: "completed == true")
        
        if let sessions = try? dataManager.viewContext.fetch(request) {
            let totalDuration = sessions.reduce(0.0) { sum, session in
                sum + (session.value(forKey: "duration") as? TimeInterval ?? 0)
            }
            averageSessionTime = totalDuration / Double(sessions.count)
        }
    }
    
    // MARK: - Computed Properties
    var currentPhaseText: String {
        switch currentPhase {
        case .inhale:
            return "Nefes Al"
        case .hold:
            return "Tut"
        case .exhale:
            return "Nefes Ver"
        }
    }
    
    var currentPhaseColor: Color {
        switch currentPhase {
        case .inhale:
            return AppColors.success
        case .hold:
            return AppColors.warning
        case .exhale:
            return AppColors.primary
        }
    }
    
    var formattedTimeRemaining: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var formattedTotalTime: String {
        let minutes = Int(totalTime) / 60
        let seconds = Int(totalTime) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var completionRate: Double {
        guard totalSessions > 0 else { return 0 }
        return Double(completedSessions) / Double(totalSessions) * 100
    }
}

// MARK: - Breathing Phase
enum BreathingPhase {
    case inhale
    case hold
    case exhale
}
