import SwiftUI

struct StreaksView: View {
    @ObservedObject var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                
                Text("Seri Sayaçları")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StreakCard(
                    title: "Mevcut Seri",
                    value: "\(viewModel.currentStreak)",
                    subtitle: "gün",
                    icon: "flame.fill",
                    color: AppColors.warning,
                    isActive: viewModel.currentStreak > 0
                )
                
                StreakCard(
                    title: "En Uzun Seri",
                    value: "\(viewModel.longestStreak)",
                    subtitle: "gün",
                    icon: "trophy.fill",
                    color: AppColors.primary,
                    isActive: false
                )
                
                StreakCard(
                    title: "Bu Hafta",
                    value: "\(viewModel.weeklyStreak)",
                    subtitle: "gün",
                    icon: "calendar",
                    color: AppColors.success,
                    isActive: viewModel.weeklyStreak > 0
                )
            }
            
            // Streak motivation
            if viewModel.currentStreak > 0 {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(AppColors.warning)
                            .font(.caption)
                        
                        Text("Harika gidiyorsunuz!")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        
                        Spacer()
                    }
                    
                    Text("\(viewModel.currentStreak) günlük serinizi koruyun. Her gün bir aktivite yaparak serinizi sürdürün!")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.leading)
                }
                .padding(.top, 8)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(AppColors.primary)
                            .font(.caption)
                        
                        Text("Seri başlatın!")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        
                        Spacer()
                    }
                    
                    Text("Bugün bir mindful duraklama veya alternatif aktivite yaparak serinizi başlatın!")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.leading)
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

struct StreakCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let color: Color
    let isActive: Bool
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 60, height: 60)
                
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                    .animation(
                        isActive ? 
                        .easeInOut(duration: 1.0).repeatForever(autoreverses: true) : 
                        .default,
                        value: isAnimating
                    )
            }
            .onAppear {
                if isActive {
                    isAnimating = true
                }
            }
            
            VStack(spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(AppColors.text)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    StreaksView(viewModel: ProgressViewModel())
}
