import SwiftUI

struct EmptyGoalsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "target")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Henüz hedef belirlemediniz")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Yeni hedefler ekleyerek ilerlemenizi takip edin!")
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    EmptyGoalsView()
}
