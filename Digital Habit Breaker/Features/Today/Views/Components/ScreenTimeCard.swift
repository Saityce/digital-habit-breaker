import SwiftUI

struct ScreenTimeCard: View {
    @ObservedObject var viewModel: TodayViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "iphone")
                    .foregroundColor(AppColors.primary)
                Text("Bugünkü Ekran Süresi")
                    .font(.headline)
                Spacer()
                
                if viewModel.isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.formattedScreenTime)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(viewModel.isOverDailyGoal ? AppColors.warning : AppColors.text)
                    
                    Text("Hedef: \(viewModel.formattedDailyGoal)")
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    if viewModel.remainingTime > 0 {
                        Text("Kalan: \(viewModel.formattedRemainingTime)")
                            .font(.caption)
                            .foregroundColor(AppColors.success)
                    }
                }
                
                Spacer()
                
                CircularProgressView(
                    progress: viewModel.screenTimePercentage,
                    color: viewModel.progressColor
                )
                .frame(width: 80, height: 80)
            }
            
            // Progress bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("İlerleme")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Spacer()
                    
                    Text("\(Int(viewModel.screenTimePercentage * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(viewModel.progressColor)
                }
                
                ProgressBar(
                    progress: viewModel.screenTimePercentage,
                    color: viewModel.progressColor
                )
            }
            
            if viewModel.isOverDailyGoal {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(AppColors.warning)
                    Text("Günlük hedefinizi aştınız")
                        .font(.caption)
                        .foregroundColor(AppColors.warning)
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct CircularProgressView: View {
    let progress: Double
    let color: Color
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColors.background, lineWidth: 8)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.8), value: progress)
            
            VStack(spacing: 2) {
                Text("\(Int(progress * 100))")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(color)
                
                Text("%")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
    }
}

struct ProgressBar: View {
    let progress: Double
    let color: Color
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(AppColors.background)
                    .frame(height: 8)
                    .cornerRadius(4)
                
                Rectangle()
                    .fill(color)
                    .frame(width: geometry.size.width * progress, height: 8)
                    .cornerRadius(4)
                    .animation(.easeInOut(duration: 0.6), value: progress)
            }
        }
        .frame(height: 8)
    }
}
