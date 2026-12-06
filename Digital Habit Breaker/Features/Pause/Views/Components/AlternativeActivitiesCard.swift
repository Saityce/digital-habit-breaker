import SwiftUI

struct AlternativeActivitiesCard: View {
    @ObservedObject var viewModel: PauseViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundColor(AppColors.success)
                    .font(.title2)
                Text("Alternatif Aktiviteler")
                    .font(.headline)
                Spacer()
            }
            
            Text("Ekran sürenizi azaltmak için yapabileceğiniz aktiviteler")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                AlternativeActivityItem(
                    title: "Fiziksel Egzersiz",
                    description: "10 dakika yoga veya stretching",
                    icon: "figure.walk",
                    color: AppColors.success
                )
                
                AlternativeActivityItem(
                    title: "Kitap Okuma",
                    description: "Favori kitabınızdan birkaç sayfa",
                    icon: "book.fill",
                    color: AppColors.primary
                )
                
                AlternativeActivityItem(
                    title: "Meditasyon",
                    description: "5 dakika sessiz oturma",
                    icon: "brain.head.profile",
                    color: AppColors.warning
                )
                
                AlternativeActivityItem(
                    title: "Doğa Yürüyüşü",
                    description: "Kısa bir yürüyüş",
                    icon: "leaf.arrow.circlepath",
                    color: AppColors.success
                )
            }
            
            Button(action: {
                viewModel.showingAlternatives = true
            }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Daha Fazla Aktivite")
                }
                .foregroundColor(AppColors.primary)
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppColors.primary.opacity(0.1))
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct AlternativeActivityItem: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
                
                Spacer()
            }
            
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.text)
            
            Text(description)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.leading)
        }
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    AlternativeActivitiesCard(viewModel: PauseViewModel())
}
