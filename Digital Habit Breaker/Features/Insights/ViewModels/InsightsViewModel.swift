import Foundation
import Combine
import CoreData
import SwiftUI

@MainActor
class InsightsViewModel: ObservableObject {
    @Published var selectedTimeframe: Timeframe = .weekly
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Chart data
    @Published var usageData: [UsageDataPoint] = []
    @Published var peakUsageTimes: [PeakUsageTime] = []
    @Published var habitPatterns: [HabitPattern] = []
    @Published var productivityScore: Double = 0
    @Published var weeklyAverage: TimeInterval = 0
    
    // Analytics
    @Published var totalScreenTime: TimeInterval = 0
    @Published var averageDailyUsage: TimeInterval = 0
    @Published var mostProductiveDay: String = ""
    @Published var leastProductiveDay: String = ""
    
    private var cancellables = Set<AnyCancellable>()
    private let dataManager = DataManager.shared
    private let mockDataService = MockDataService()
    
    init() {
        setupBindings()
        loadInsightsData()
    }
    
    private func setupBindings() {
        // Mock data service bindings (simulator için)
        #if targetEnvironment(simulator)
        mockDataService.$mockScreenTimeData
            .sink { [weak self] data in
                self?.processMockData(data)
            }
            .store(in: &cancellables)
        #endif
    }
    
    func loadInsightsData() {
        isLoading = true
        
        Task {
            await loadUsageData()
            await analyzePeakUsageTimes()
            await detectHabitPatterns()
            await calculateProductivityMetrics()
            
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    func refreshData() {
        loadInsightsData()
        
        #if targetEnvironment(simulator)
        mockDataService.refreshMockData()
        #endif
    }
    
    // MARK: - Data Loading
    private func loadUsageData() async {
        let calendar = Calendar.current
        let today = Date()
        
        var dataPoints: [UsageDataPoint] = []
        
        switch selectedTimeframe {
        case .daily:
            // Son 24 saat - saatlik veri
            for hour in 0..<24 {
                let date = calendar.date(byAdding: .hour, value: -hour, to: today) ?? today
                let usage = await getHourlyUsage(for: date)
                dataPoints.append(UsageDataPoint(
                    date: date,
                    screenTime: usage,
                    productiveTime: usage * 0.6, // Mock productive time
                    socialMediaTime: usage * 0.3,
                    entertainmentTime: usage * 0.1
                ))
            }
            
        case .weekly:
            // Son 7 gün - günlük veri
            for day in 0..<7 {
                let date = calendar.date(byAdding: .day, value: -day, to: today) ?? today
                let usage = await getDailyUsage(for: date)
                dataPoints.append(UsageDataPoint(
                    date: date,
                    screenTime: usage,
                    productiveTime: usage * 0.6,
                    socialMediaTime: usage * 0.3,
                    entertainmentTime: usage * 0.1
                ))
            }
            
        case .monthly:
            // Son 30 gün - günlük veri
            for day in 0..<30 {
                let date = calendar.date(byAdding: .day, value: -day, to: today) ?? today
                let usage = await getDailyUsage(for: date)
                dataPoints.append(UsageDataPoint(
                    date: date,
                    screenTime: usage,
                    productiveTime: usage * 0.6,
                    socialMediaTime: usage * 0.3,
                    entertainmentTime: usage * 0.1
                ))
            }
        }
        
        await MainActor.run {
            self.usageData = dataPoints.reversed()
        }
    }
    
    private func getHourlyUsage(for date: Date) async -> TimeInterval {
        // Mock hourly data - gerçek uygulamada Core Data'dan çekilecek
        let hour = Calendar.current.component(.hour, from: date)
        let baseUsage: TimeInterval = 1800 // 30 dakika base
        
        // Peak hours: 9-11, 14-16, 19-22
        if (9...11).contains(hour) || (14...16).contains(hour) || (19...22).contains(hour) {
            return baseUsage * Double.random(in: 1.5...2.5)
        } else if (0...6).contains(hour) {
            return baseUsage * Double.random(in: 0.1...0.5)
        } else {
            return baseUsage * Double.random(in: 0.8...1.2)
        }
    }
    
    private func getDailyUsage(for date: Date) async -> TimeInterval {
        // Mock daily data - gerçek uygulamada Core Data'dan çekilecek
        let weekday = Calendar.current.component(.weekday, from: date)
        
        // Weekend vs weekday
        if weekday == 1 || weekday == 7 { // Sunday or Saturday
            return TimeInterval.random(in: 6 * 3600...10 * 3600) // 6-10 hours
        } else {
            return TimeInterval.random(in: 4 * 3600...8 * 3600) // 4-8 hours
        }
    }
    
    // MARK: - Peak Usage Analysis
    private func analyzePeakUsageTimes() async {
        var peakTimes: [PeakUsageTime] = []
        
        // Analyze hourly patterns
        for hour in 0..<24 {
            let totalUsage = usageData
                .filter { Calendar.current.component(.hour, from: $0.date) == hour }
                .reduce(0) { $0 + $1.screenTime }
            
            let averageUsage = totalUsage / Double(max(usageData.count, 1))
            
            if averageUsage > 0 {
                peakTimes.append(PeakUsageTime(
                    hour: hour,
                    averageUsage: averageUsage,
                    isPeak: averageUsage > getAverageUsage() * 1.5
                ))
            }
        }
        
        await MainActor.run {
            self.peakUsageTimes = peakTimes.sorted { $0.averageUsage > $1.averageUsage }
        }
    }
    
    // MARK: - Habit Pattern Detection
    private func detectHabitPatterns() async {
        var patterns: [HabitPattern] = []
        
        // Morning usage pattern
        let morningUsage = usageData
            .filter { Calendar.current.component(.hour, from: $0.date) >= 6 && Calendar.current.component(.hour, from: $0.date) <= 9 }
            .reduce(0) { $0 + $1.screenTime }
        
        if morningUsage > 0 {
            patterns.append(HabitPattern(
                name: "Sabah Kullanımı",
                description: "Güne başlarken ekran kullanımı",
                frequency: "Günlük",
                averageDuration: morningUsage / Double(max(usageData.count, 1)),
                successRate: 0.7,
                recommendation: "Sabah ilk 30 dakika ekran kullanmayın"
            ))
        }
        
        // Evening usage pattern
        let eveningUsage = usageData
            .filter { Calendar.current.component(.hour, from: $0.date) >= 20 && Calendar.current.component(.hour, from: $0.date) <= 23 }
            .reduce(0) { $0 + $1.screenTime }
        
        if eveningUsage > 0 {
            patterns.append(HabitPattern(
                name: "Akşam Kullanımı",
                description: "Yatmadan önce ekran kullanımı",
                frequency: "Günlük",
                averageDuration: eveningUsage / Double(max(usageData.count, 1)),
                successRate: 0.4,
                recommendation: "Yatmadan 1 saat önce ekran kullanmayı bırakın"
            ))
        }
        
        // Weekend vs weekday pattern
        let weekdayUsage = usageData
            .filter { Calendar.current.component(.weekday, from: $0.date) != 1 && Calendar.current.component(.weekday, from: $0.date) != 7 }
            .reduce(0) { $0 + $1.screenTime }
        
        let weekendUsage = usageData
            .filter { Calendar.current.component(.weekday, from: $0.date) == 1 || Calendar.current.component(.weekday, from: $0.date) == 7 }
            .reduce(0) { $0 + $1.screenTime }
        
        if weekdayUsage > 0 && weekendUsage > 0 {
            let weekdayCount = usageData.filter { Calendar.current.component(.weekday, from: $0.date) != 1 && Calendar.current.component(.weekday, from: $0.date) != 7 }.count
            let weekendCount = usageData.filter { Calendar.current.component(.weekday, from: $0.date) == 1 || Calendar.current.component(.weekday, from: $0.date) == 7 }.count
            
            let weekdayAvg = weekdayUsage / Double(max(weekdayCount, 1))
            let weekendAvg = weekendUsage / Double(max(weekendCount, 1))
            
            patterns.append(HabitPattern(
                name: "Hafta Sonu vs Hafta İçi",
                description: "Hafta sonu daha fazla ekran kullanımı",
                frequency: "Haftalık",
                averageDuration: weekendAvg,
                successRate: weekendAvg > weekdayAvg ? 0.3 : 0.8,
                recommendation: "Hafta sonu aktivitelerinizi çeşitlendirin"
            ))
        }
        
        await MainActor.run {
            self.habitPatterns = patterns
        }
    }
    
    // MARK: - Productivity Metrics
    private func calculateProductivityMetrics() async {
        guard !usageData.isEmpty else { return }
        
        let totalTime = usageData.reduce(0) { $0 + $1.screenTime }
        let totalProductiveTime = usageData.reduce(0) { $0 + $1.productiveTime }
        
        await MainActor.run {
            self.totalScreenTime = totalTime
            self.averageDailyUsage = totalTime / Double(usageData.count)
            self.productivityScore = totalTime > 0 ? (totalProductiveTime / totalTime) * 100 : 0
            
            // Find most/least productive days
            if let mostProductive = usageData.max(by: { $0.productiveTime < $1.productiveTime }) {
                self.mostProductiveDay = formatDate(mostProductive.date)
            }
            
            if let leastProductive = usageData.min(by: { $0.productiveTime < $1.productiveTime }) {
                self.leastProductiveDay = formatDate(leastProductive.date)
            }
        }
    }
    
    // MARK: - Helper Methods
    private func getAverageUsage() -> TimeInterval {
        guard !usageData.isEmpty else { return 0 }
        return usageData.reduce(0) { $0 + $1.screenTime } / Double(usageData.count)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
    
    private func processMockData(_ data: [ScreenTimeData]) {
        // Mock data processing for simulator
        let dataPoints = data.map { screenTimeData in
            UsageDataPoint(
                date: screenTimeData.date,
                screenTime: screenTimeData.totalTime,
                productiveTime: screenTimeData.productiveTime,
                socialMediaTime: screenTimeData.socialMediaTime,
                entertainmentTime: screenTimeData.entertainmentTime
            )
        }
        
        usageData = dataPoints
        weeklyAverage = mockDataService.getWeeklyAverage()
        productivityScore = mockDataService.getProductivityScore()
    }
}

// MARK: - Models
enum Timeframe: String, CaseIterable {
    case daily = "Günlük"
    case weekly = "Haftalık"
    case monthly = "Aylık"
}

struct UsageDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let screenTime: TimeInterval
    let productiveTime: TimeInterval
    let socialMediaTime: TimeInterval
    let entertainmentTime: TimeInterval
    
    var formattedScreenTime: String {
        let hours = Int(screenTime) / 3600
        let minutes = Int(screenTime) % 3600 / 60
        return "\(hours)sa \(minutes)dk"
    }
}

struct PeakUsageTime: Identifiable {
    let id = UUID()
    let hour: Int
    let averageUsage: TimeInterval
    let isPeak: Bool
    
    var formattedHour: String {
        return String(format: "%02d:00", hour)
    }
    
    var formattedUsage: String {
        let minutes = Int(averageUsage) / 60
        return "\(minutes)dk"
    }
}

struct HabitPattern: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let frequency: String
    let averageDuration: TimeInterval
    let successRate: Double
    let recommendation: String
    
    var formattedDuration: String {
        let minutes = Int(averageDuration) / 60
        return "\(minutes) dakika"
    }
    
    var successRatePercentage: String {
        return "\(Int(successRate * 100))%"
    }
}
