import SwiftUI

struct MotivationalMessageCard: View {
    let message: String
    @State private var isAnimating = false
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "lightbulb.fill")
                .foregroundColor(AppColors.warning)
                .font(.title2)
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: isAnimating)
                .onAppear {
                    isAnimating = true
                }
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(AppColors.text)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color.white, AppColors.warning.opacity(0.1)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    MotivationalMessageCard(message: "Her gün yeni bir başlangıç! 🌅")
}
