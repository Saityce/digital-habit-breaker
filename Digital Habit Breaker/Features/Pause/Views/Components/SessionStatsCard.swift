import SwiftUI

struct SessionStatsCard: View {
    @ObservedObject var viewModel: PauseViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(AppColors.primary)
                    .font(.title2)
                Text("Session İstatistikleri")
                    .font(.headline)
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                SessionStatItem(
                    title: "Toplam",
                    value: "\(viewModel.totalSessions)",
                    icon: "number.circle.fill",
                    color: AppColors.primary
                )
                
                SessionStatItem(
                    title: "Tamamlanan",
                    value: "\(viewModel.completedSessions)",
                    icon: "checkmark.circle.fill",
                    color: AppColors.success
                )
                
                SessionStatItem(
                    title: "Ortalama",
                    value: formatTime(viewModel.averageSessionTime),
                    icon: "clock.fill",
                    color: AppColors.warning
                )
            }
            
            // Completion rate
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Tamamlanma Oranı")
                        .font(.subheadline)
                        .foregroundColor(AppColors.text)
                    
                    Spacer()
                    
                    Text("\(Int(viewModel.completionRate))%")
                        .font(.headline)
                        .foregroundColor(AppColors.success)
                }
                
                ProgressBar(
                    progress: viewModel.completionRate / 100,
                    color: AppColors.success
                )
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return "\(minutes):\(String(format: "%02d", seconds))"
    }
}

struct SessionStatItem: View {
    let title: String
    let value: String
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
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    SessionStatsCard(viewModel: PauseViewModel())
}
