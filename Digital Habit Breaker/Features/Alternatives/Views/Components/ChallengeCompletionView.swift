import SwiftUI

struct ChallengeCompletionView: View {
    let challenge: DailyChallenge?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                Spacer()
                
                // Success icon
                Image(systemName: "trophy.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.system(size: 80))
                    .scaleEffect(1.2)
                    .animation(.spring(response: 0.6, dampingFraction: 0.6), value: true)
                
                // Congratulations text
                VStack(spacing: 16) {
                    Text("Tebrikler!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.text)
                    
                    if let challenge = challenge {
                        Text("'\(challenge.title)' zorluğunu tamamladınız!")
                            .font(.title2)
                            .foregroundColor(AppColors.text)
                            .multilineTextAlignment(.center)
                        
                        Text(challenge.reward)
                            .font(.headline)
                            .foregroundColor(AppColors.success)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("Günlük zorluğu tamamladınız!")
                            .font(.title2)
                            .foregroundColor(AppColors.text)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Stats
                VStack(spacing: 16) {
                    Text("Bugünkü Başarılarınız")
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    
                    HStack(spacing: 24) {
                        StatItem(
                            icon: "checkmark.circle.fill",
                            value: "1",
                            label: "Zorluk",
                            color: AppColors.success
                        )
                        
                        StatItem(
                            icon: "star.fill",
                            value: "+10",
                            label: "Puan",
                            color: AppColors.warning
                        )
                        
                        StatItem(
                            icon: "flame.fill",
                            value: "🔥",
                            label: "Motivasyon",
                            color: AppColors.primary
                        )
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                
                Spacer()
                
                // Action buttons
                VStack(spacing: 16) {
                    Button(action: {
                        // Share achievement
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Başarıyı Paylaş")
                        }
                        .font(.headline)
                        .foregroundColor(AppColors.primary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.primary.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Devam Et")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.success)
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
            .background(AppColors.background)
            .navigationTitle("Zorluk Tamamlandı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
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
            
            Text(label)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ChallengeCompletionView(
        challenge: DailyChallenge(
            title: "Sabah Ritüeli",
            description: "Güne başlarken ilk 30 dakika ekran kullanmayın",
            category: .morning,
            difficulty: .easy,
            reward: "Gün boyu daha iyi odaklanma"
        )
    )
}
