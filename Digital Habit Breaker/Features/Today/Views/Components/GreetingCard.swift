import SwiftUI

struct GreetingCard: View {
    let message: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "hand.wave.fill")
                .foregroundColor(AppColors.primary)
                .font(.title2)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(AppColors.text)
                .multilineTextAlignment(.leading)
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    GreetingCard(message: "Günaydın! Bugün ekran sürenizi kontrol altında tutmaya hazır mısınız?")
}
