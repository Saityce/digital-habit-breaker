import SwiftUI

struct SummaryCardsView: View {
    @ObservedObject var viewModel: InsightsViewModel
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            SummaryCard(
                title: "Toplam Süre",
                value: formatTime(viewModel.totalScreenTime),
                subtitle: "Bu dönemde",
                icon: "clock.fill",
                color: AppColors.primary
            )
            
            SummaryCard(
                title: "Ortalama",
                value: formatTime(viewModel.averageDailyUsage),
                subtitle: "Günlük kullanım",
                icon: "chart.bar.fill",
                color: AppColors.warning
            )
            
            SummaryCard(
                title: "Üretkenlik",
                value: "\(Int(viewModel.productivityScore))%",
                subtitle: "Başarı oranı",
                icon: "brain.head.profile",
                color: AppColors.success
            )
            
            SummaryCard(
                title: "Haftalık Ortalama",
                value: formatTime(viewModel.weeklyAverage),
                subtitle: "Son 7 gün",
                icon: "calendar",
                color: AppColors.primary
            )
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let hours = Int(time) / 3600
        let minutes = Int(time) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)sa \(minutes)dk"
        } else {
            return "\(minutes)dk"
        }
    }
}

struct SummaryCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    SummaryCardsView(viewModel: InsightsViewModel())
}
