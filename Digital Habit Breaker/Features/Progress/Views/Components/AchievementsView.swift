import SwiftUI

struct AchievementsView: View {
    @ObservedObject var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                
                Text("Başarılar")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                Text("\(viewModel.unlockedAchievements.count)/\(viewModel.unlockedAchievements.count + viewModel.lockedAchievements.count)")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            if viewModel.unlockedAchievements.isEmpty && viewModel.lockedAchievements.isEmpty {
                EmptyAchievementsView()
            } else {
                // Unlocked achievements
                if !viewModel.unlockedAchievements.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Açılan Başarılar")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(viewModel.unlockedAchievements) { achievement in
                                AchievementCard(achievement: achievement, isUnlocked: true)
                            }
                        }
                    }
                }
                
                // Locked achievements
                if !viewModel.lockedAchievements.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Kilitli Başarılar")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.secondaryText)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(viewModel.lockedAchievements) { achievement in
                                AchievementCard(achievement: achievement, isUnlocked: false)
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(isUnlocked ? achievement.rarityColor.opacity(0.2) : Color.gray.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: achievement.icon)
                    .foregroundColor(isUnlocked ? achievement.rarityColor : .gray)
                    .font(.title2)
                    .opacity(isUnlocked ? 1.0 : 0.5)
            }
            
            VStack(spacing: 4) {
                Text(achievement.title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(isUnlocked ? AppColors.text : AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                
                Text(achievement.rarity.rawValue)
                    .font(.caption2)
                    .foregroundColor(isUnlocked ? .white : .gray)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isUnlocked ? achievement.rarityColor : Color.gray)
                    .cornerRadius(4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(isUnlocked ? Color.white : Color.gray.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isUnlocked ? achievement.rarityColor.opacity(0.3) : Color.gray.opacity(0.3), lineWidth: 1)
        )
    }
}

struct EmptyAchievementsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "trophy")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Henüz başarı açmadınız")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Hedeflerinizi tamamlayarak başarılar açın!")
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    AchievementsView(viewModel: ProgressViewModel())
}
