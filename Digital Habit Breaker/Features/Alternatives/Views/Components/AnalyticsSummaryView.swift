import SwiftUI

struct AnalyticsSummaryView: View {
    @ObservedObject var viewModel: AlternativesViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(AppColors.primary)
                    .font(.title2)
                Text("Aktivite İstatistikleri")
                    .font(.headline)
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                AnalyticsCard(
                    title: "Toplam Tamamlanan",
                    value: "\(viewModel.totalCompletions)",
                    subtitle: "Aktivite",
                    icon: "checkmark.circle.fill",
                    color: AppColors.success
                )
                
                AnalyticsCard(
                    title: "Haftalık Seri",
                    value: "\(viewModel.weeklyStreak)",
                    subtitle: "Gün",
                    icon: "flame.fill",
                    color: AppColors.warning
                )
                
                AnalyticsCard(
                    title: "Favori Kategori",
                    value: viewModel.favoriteCategory.isEmpty ? "Yok" : viewModel.favoriteCategory,
                    subtitle: "En çok kullanılan",
                    icon: "heart.fill",
                    color: AppColors.primary
                )
                
                AnalyticsCard(
                    title: "Ortalama Puan",
                    value: String(format: "%.1f", viewModel.averageRating),
                    subtitle: "5 üzerinden",
                    icon: "star.fill",
                    color: AppColors.warning
                )
            }
            
            // Weekly progress
            if viewModel.weeklyStreak > 0 {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Bu Hafta")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        
                        Spacer()
                        
                        Text("\(viewModel.weeklyStreak)/7 gün")
                            .font(.caption)
                            .foregroundColor(AppColors.primary)
                    }
                    
                    ProgressBar(
                        progress: Double(viewModel.weeklyStreak) / 7.0,
                        color: AppColors.primary
                    )
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct AnalyticsCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.text)
                .multilineTextAlignment(.center)
            
            Text(subtitle)
                .font(.caption2)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    AnalyticsSummaryView(viewModel: AlternativesViewModel())
}
