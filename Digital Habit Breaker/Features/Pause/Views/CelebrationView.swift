import SwiftUI

struct CelebrationView: View {
    @ObservedObject var viewModel: PauseViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingConfetti = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Celebration icon
            ZStack {
                Circle()
                    .fill(AppColors.success.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "star.fill")
                    .foregroundColor(AppColors.success)
                    .font(.system(size: 60))
                    .scaleEffect(showingConfetti ? 1.2 : 1.0)
                    .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: showingConfetti)
            }
            .onAppear {
                showingConfetti = true
            }
            
            // Congratulations text
            VStack(spacing: 16) {
                Text("Tebrikler! 🎉")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.success)
                
                Text("Mindful duraklama session'ınızı başarıyla tamamladınız")
                    .font(.title3)
                    .foregroundColor(AppColors.text)
                    .multilineTextAlignment(.center)
                
                Text("Süre: \(viewModel.formattedTotalTime)")
                    .font(.headline)
                    .foregroundColor(AppColors.primary)
            }
            
            // Stats summary
            VStack(spacing: 12) {
                Text("Session Özeti")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                HStack(spacing: 24) {
                    StatSummaryItem(
                        title: "Toplam",
                        value: "\(viewModel.totalSessions + 1)",
                        icon: "number.circle.fill"
                    )
                    
                    StatSummaryItem(
                        title: "Tamamlanan",
                        value: "\(viewModel.completedSessions + 1)",
                        icon: "checkmark.circle.fill"
                    )
                    
                    StatSummaryItem(
                        title: "Oran",
                        value: "\(Int((Double(viewModel.completedSessions + 1) / Double(viewModel.totalSessions + 1)) * 100))%",
                        icon: "percent"
                    )
                }
            }
            .padding()
            .background(AppColors.background)
            .cornerRadius(16)
            
            Spacer()
            
            // Action buttons
            VStack(spacing: 16) {
                Button(action: {
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Devam Et")
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.success)
                    .cornerRadius(12)
                }
                
                Button(action: {
                    dismiss()
                    viewModel.startSession()
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Tekrar Başla")
                    }
                    .foregroundColor(AppColors.primary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(12)
                }
            }
        }
        .padding(32)
        .background(
            LinearGradient(
                colors: [Color.white, AppColors.success.opacity(0.1)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .navigationBarHidden(true)
    }
}

struct StatSummaryItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(AppColors.primary)
                .font(.title2)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
    }
}

#Preview {
    CelebrationView(viewModel: PauseViewModel())
}
