import SwiftUI

struct DailyChallengeCard: View {
    let challenge: DailyChallenge
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "trophy.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Günlük Zorluk")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(challenge.title)
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                }
                
                Spacer()
                
                // Difficulty badge
                Text(challenge.difficulty.rawValue)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(challenge.difficulty.color)
                    .cornerRadius(8)
            }
            
            Text(challenge.description)
                .font(.subheadline)
                .foregroundColor(AppColors.text)
                .multilineTextAlignment(.leading)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ödül")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(challenge.reward)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(AppColors.success)
                }
                
                Spacer()
                
                // Category icon
                Image(systemName: challenge.category.icon)
                    .foregroundColor(challenge.category.color)
                    .font(.title2)
            }
            
            // Progress indicator (mock)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("İlerleme")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Spacer()
                    
                    Text("0%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.primary)
                }
                
                ProgressBar(
                    progress: 0.0,
                    color: AppColors.primary
                )
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.white, challenge.category.color.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    DailyChallengeCard(
        challenge: DailyChallenge(
            title: "Sabah Ritüeli",
            description: "Güne başlarken ilk 30 dakika ekran kullanmayın",
            category: .morning,
            difficulty: .easy,
            reward: "Gün boyu daha iyi odaklanma"
        )
    )
}
