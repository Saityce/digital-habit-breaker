import Foundation

class MockDataService: ObservableObject {
    @Published var mockScreenTimeData: [ScreenTimeData] = []
    @Published var mockAppUsageData: [AppUsage] = []
    
    init() {
        generateMockData()
    }
    
    private func generateMockData() {
        // Son 7 gün için mock data
        let calendar = Calendar.current
        let today = Date()
        
        for dayOffset in 0..<7 {
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            
            let dailyTime = TimeInterval.random(in: 2 * 3600...10 * 3600) // 2-10 saat
            let screenTimeData = ScreenTimeData(
                date: date,
                totalTime: dailyTime,
                productiveTime: dailyTime * Double.random(in: 0.3...0.7),
                socialMediaTime: dailyTime * Double.random(in: 0.2...0.5),
                entertainmentTime: dailyTime * Double.random(in: 0.1...0.4)
            )
            
            mockScreenTimeData.append(screenTimeData)
        }
        
        // Mock app usage data
        mockAppUsageData = [
            AppUsage(appName: "Instagram", usageTime: TimeInterval.random(in: 1800...7200), sessions: Int.random(in: 5...20)),
            AppUsage(appName: "TikTok", usageTime: TimeInterval.random(in: 900...5400), sessions: Int.random(in: 3...15)),
            AppUsage(appName: "YouTube", usageTime: TimeInterval.random(in: 1200...3600), sessions: Int.random(in: 2...10)),
            AppUsage(appName: "WhatsApp", usageTime: TimeInterval.random(in: 600...1800), sessions: Int.random(in: 10...30)),
            AppUsage(appName: "Safari", usageTime: TimeInterval.random(in: 300...1200), sessions: Int.random(in: 5...15)),
            AppUsage(appName: "Twitter", usageTime: TimeInterval.random(in: 600...2400), sessions: Int.random(in: 3...12)),
            AppUsage(appName: "Netflix", usageTime: TimeInterval.random(in: 900...3600), sessions: Int.random(in: 1...5)),
            AppUsage(appName: "Spotify", usageTime: TimeInterval.random(in: 300...1800), sessions: Int.random(in: 2...8))
        ]
    }
    
    func getWeeklyAverage() -> TimeInterval {
        guard !mockScreenTimeData.isEmpty else { return 0 }
        let total = mockScreenTimeData.reduce(0) { $0 + $1.totalTime }
        return total / Double(mockScreenTimeData.count)
    }
    
    func getProductivityScore() -> Double {
        guard !mockScreenTimeData.isEmpty else { return 0 }
        let totalTime = mockScreenTimeData.reduce(0) { $0 + $1.totalTime }
        let productiveTime = mockScreenTimeData.reduce(0) { $0 + $1.productiveTime }
        return (productiveTime / totalTime) * 100
    }
    
    func getTrendData() -> [TrendData] {
        return mockScreenTimeData.enumerated().map { index, data in
            TrendData(
                day: index,
                screenTime: data.totalTime,
                productivity: (data.productiveTime / data.totalTime) * 100
            )
        }
    }
    
    func refreshMockData() {
        generateMockData()
    }
}

// MARK: - Mock Data Models
struct ScreenTimeData: Identifiable {
    let id = UUID()
    let date: Date
    let totalTime: TimeInterval
    let productiveTime: TimeInterval
    let socialMediaTime: TimeInterval
    let entertainmentTime: TimeInterval
    
    var formattedTotalTime: String {
        let hours = Int(totalTime) / 3600
        let minutes = Int(totalTime) % 3600 / 60
        return "\(hours)sa \(minutes)dk"
    }
}

struct TrendData: Identifiable {
    let id = UUID()
    let day: Int
    let screenTime: TimeInterval
    let productivity: Double
    
    var dayName: String {
        let days = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
        return days[day]
    }
}
