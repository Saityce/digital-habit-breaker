import SwiftUI
import Charts

struct PeakUsageView: View {
    @ObservedObject var viewModel: InsightsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                Text("Pik Kullanım Zamanları")
                    .font(.headline)
                Spacer()
            }
            
            if viewModel.peakUsageTimes.isEmpty {
                EmptyPeakUsageView()
            } else {
                // Peak usage chart
                Chart {
                    ForEach(viewModel.peakUsageTimes.prefix(12)) { peakTime in
                        BarMark(
                            x: .value("Saat", peakTime.formattedHour),
                            y: .value("Kullanım", peakTime.averageUsage / 60) // Convert to minutes
                        )
                        .foregroundStyle(
                            peakTime.isPeak ? AppColors.warning : AppColors.primary.opacity(0.6)
                        )
                        .cornerRadius(4)
                    }
                }
                .frame(height: 150)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let doubleValue = value.as(Double.self) {
                                Text("\(Int(doubleValue))dk")
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText)
                            }
                        }
                    }
                }
                
                // Peak time insights
                VStack(spacing: 12) {
                    if let topPeak = viewModel.peakUsageTimes.first(where: { $0.isPeak }) {
                        PeakInsightCard(
                            title: "En Yoğun Saat",
                            value: topPeak.formattedHour,
                            description: "Bu saatte ortalama \(topPeak.formattedUsage) ekran kullanımı",
                            color: AppColors.warning,
                            icon: "exclamationmark.triangle.fill"
                        )
                    }
                    
                    HStack(spacing: 12) {
                        PeakInsightCard(
                            title: "Sabah",
                            value: getMorningPeak(),
                            description: "6:00-12:00 arası",
                            color: AppColors.success,
                            icon: "sunrise.fill"
                        )
                        
                        PeakInsightCard(
                            title: "Akşam",
                            value: getEveningPeak(),
                            description: "18:00-24:00 arası",
                            color: AppColors.primary,
                            icon: "sunset.fill"
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private func getMorningPeak() -> String {
        let morningPeaks = viewModel.peakUsageTimes.filter { $0.hour >= 6 && $0.hour <= 12 }
        if let peak = morningPeaks.max(by: { $0.averageUsage < $1.averageUsage }) {
            return peak.formattedHour
        }
        return "N/A"
    }
    
    private func getEveningPeak() -> String {
        let eveningPeaks = viewModel.peakUsageTimes.filter { $0.hour >= 18 && $0.hour <= 24 }
        if let peak = eveningPeaks.max(by: { $0.averageUsage < $1.averageUsage }) {
            return peak.formattedHour
        }
        return "N/A"
    }
}

struct PeakInsightCard: View {
    let title: String
    let value: String
    let description: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(AppColors.text)
            
            Text(description)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
        .frame(maxWidth: .infinity)
    }
}

struct EmptyPeakUsageView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "clock.badge.questionmark")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Pik kullanım verisi bulunamadı")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
        }
        .frame(height: 150)
    }
}

#Preview {
    PeakUsageView(viewModel: InsightsViewModel())
}
