import SwiftUI

struct ProgressRingsView: View {
    @ObservedObject var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Günlük İlerleme")
                .font(.headline)
                .foregroundColor(AppColors.text)
            
            HStack(spacing: 20) {
                // Screen Time Ring
                ProgressRing(
                    progress: viewModel.screenTimeProgress,
                    title: "Ekran Süresi",
                    subtitle: "4 saat hedefi",
                    color: AppColors.primary,
                    icon: "iphone"
                )
                
                // Mindful Pause Ring
                ProgressRing(
                    progress: viewModel.mindfulPauseProgress,
                    title: "Mindful Duraklama",
                    subtitle: "3 kez hedefi",
                    color: AppColors.warning,
                    icon: "pause.circle"
                )
                
                // Alternative Activity Ring
                ProgressRing(
                    progress: viewModel.alternativeActivityProgress,
                    title: "Alternatif Aktivite",
                    subtitle: "2 aktivite hedefi",
                    color: AppColors.success,
                    icon: "leaf"
                )
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct ProgressRing: View {
    let progress: Double
    let title: String
    let subtitle: String
    let color: Color
    let icon: String
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                // Background ring
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 8)
                    .frame(width: 80, height: 80)
                
                // Progress ring
                Circle()
                    .trim(from: 0, to: animatedProgress)
                    .stroke(
                        color,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: animatedProgress)
                
                // Center content
                VStack(spacing: 2) {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title3)
                    
                    Text("\(Int(progress * 100))%")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(color)
                }
            }
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.caption2)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
        }
        .onAppear {
            animatedProgress = progress
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = newValue
            }
        }
    }
}

#Preview {
    ProgressRingsView(viewModel: ProgressViewModel())
}
