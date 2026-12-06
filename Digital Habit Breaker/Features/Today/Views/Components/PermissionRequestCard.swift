import SwiftUI

struct PermissionRequestCard: View {
    @ObservedObject var viewModel: TodayViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "lock.shield")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                Text("Screen Time İzni Gerekli")
                    .font(.headline)
                Spacer()
            }
            
            Text("Ekran sürenizi takip edebilmek ve size daha iyi öneriler sunabilmek için Screen Time iznine ihtiyacımız var.")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
            
            Button(action: {
                viewModel.requestScreenTimePermission()
            }) {
                HStack {
                    Image(systemName: "checkmark.shield")
                    Text("İzin Ver")
                }
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppColors.primary)
                .cornerRadius(12)
            }
            
            Text("Bu izin sadece cihazınızda kullanılır ve hiçbir veri dışarı gönderilmez.")
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

#Preview {
    PermissionRequestCard(viewModel: TodayViewModel())
}
