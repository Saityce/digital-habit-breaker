import SwiftUI

struct AchievementUnlockedView: View {
    let achievement: Achievement
    @Environment(\.dismiss) private var dismiss
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Achievement icon with animation
            ZStack {
                Circle()
                    .fill(achievement.rarityColor.opacity(0.2))
                    .frame(width: 120, height: 120)
                    .scaleEffect(isAnimating ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
                
                Image(systemName: achievement.icon)
                    .foregroundColor(achievement.rarityColor)
                    .font(.system(size: 50))
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isAnimating)
            }
            .onAppear {
                isAnimating = true
            }
            
            // Achievement details
            VStack(spacing: 16) {
                Text("Başarı Açıldı! 🎉")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
                
                Text(achievement.title)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(achievement.rarityColor)
                    .multilineTextAlignment(.center)
                
                Text(achievement.description)
                    .font(.subheadline)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                
                // Rarity badge
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(achievement.rarityColor)
                    
                    Text(achievement.rarity.rawValue)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(achievement.rarityColor)
                .cornerRadius(12)
            }
            
            Spacer()
            
            // Action buttons
            VStack(spacing: 12) {
                Button(action: {
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Harika!")
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.primary)
                    .cornerRadius(12)
                }
                
                Button(action: {
                    // Share achievement
                    shareAchievement()
                }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Paylaş")
                    }
                    .foregroundColor(AppColors.primary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.white, achievement.rarityColor.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .onAppear {
            // Haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .heavy)
            impactFeedback.impactOccurred()
        }
    }
    
    private func shareAchievement() {
        let text = "🎉 \(achievement.title) başarısını açtım! \(achievement.description)"
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityVC, animated: true)
        }
    }
}

#Preview {
    AchievementUnlockedView(
        achievement: Achievement(
            id: "first_goal",
            title: "İlk Adım",
            description: "İlk hedefinizi tamamladınız!",
            icon: "star.fill",
            category: .goals,
            rarity: .common
        )
    )
}
