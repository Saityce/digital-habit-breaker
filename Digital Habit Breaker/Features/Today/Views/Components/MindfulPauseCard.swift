import SwiftUI

struct MindfulPauseCard: View {
    @ObservedObject var viewModel: TodayViewModel
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "pause.circle.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                Text("Mindful Duraklama")
                    .font(.headline)
                Spacer()
            }
            
            Text("Ekran sürenizi azaltmak için kısa bir nefes egzersizi yapın")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
            
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = true
                }
                
                // Haptic feedback
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    isPressed = false
                    viewModel.triggerMindfulPause()
                }
            }) {
                HStack {
                    Image(systemName: "leaf.fill")
                        .font(.title3)
                    Text("Duraklama Başlat")
                        .font(.headline)
                }
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [AppColors.primary, AppColors.primary.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(16)
                .scaleEffect(isPressed ? 0.95 : 1.0)
                .shadow(color: AppColors.primary.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Benefits
            VStack(alignment: .leading, spacing: 8) {
                Text("Faydaları:")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                
                HStack(spacing: 16) {
                    BenefitItem(icon: "eye.fill", text: "Göz yorgunluğunu azaltır")
                    BenefitItem(icon: "brain.head.profile", text: "Odaklanmayı artırır")
                    BenefitItem(icon: "heart.fill", text: "Stresi azaltır")
                }
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct BenefitItem: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(AppColors.success)
                .font(.caption)
            
            Text(text)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
    }
}

#Preview {
    MindfulPauseCard(viewModel: TodayViewModel())
}
