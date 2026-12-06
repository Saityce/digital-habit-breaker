import SwiftUI

struct ErrorCard: View {
    let message: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(AppColors.warning)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Hata")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    ErrorCard(message: "Screen Time verisi yüklenemedi")
}
