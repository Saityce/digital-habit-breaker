import SwiftUI

struct TipOfTheDayCard: View {
    let tip: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                Text("Günün İpucu")
                    .font(.headline)
                Spacer()
            }
            
            Text(tip)
                .font(.subheadline)
                .foregroundColor(AppColors.text)
                .multilineTextAlignment(.leading)
            
            HStack {
                Spacer()
                Text("💡 Bu ipucunu uygulayarak ekran sürenizi azaltabilirsiniz")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    TipOfTheDayCard(tip: "Her 20 dakikada bir 20 saniye uzaklara bakın")
}
