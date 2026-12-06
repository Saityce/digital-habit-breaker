import SwiftUI

struct BreathingExerciseCard: View {
    @ObservedObject var viewModel: PauseViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            // Title and description
            VStack(spacing: 8) {
                Text("Nefes Egzersizi")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.text)
                
                Text("Sakinleşmek ve odaklanmak için nefesinizi takip edin")
                    .font(.subheadline)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
            }
            
            // Breathing circle
            ZStack {
                // Background circle
                Circle()
                    .fill(AppColors.background)
                    .frame(width: 200, height: 200)
                
                // Progress circle
                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(
                        viewModel.currentPhaseColor.opacity(0.3),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.3), value: viewModel.progress)
                
                // Main breathing circle
                BreathingCircle(
                    phase: viewModel.currentPhase,
                    color: viewModel.currentPhaseColor
                )
                .frame(width: 160, height: 160)
                
                // Phase text
                VStack(spacing: 8) {
                    Text(viewModel.currentPhaseText)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(viewModel.currentPhaseColor)
                    
                    if viewModel.isActive {
                        Text(viewModel.formattedTimeRemaining)
                            .font(.title2)
                            .foregroundColor(AppColors.secondaryText)
                    } else {
                        Text(viewModel.formattedTotalTime)
                            .font(.title2)
                            .foregroundColor(AppColors.secondaryText)
                    }
                }
            }
            
            // Control buttons
            HStack(spacing: 20) {
                if !viewModel.isActive {
                    Button(action: {
                        viewModel.startSession()
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Başla")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 120)
                        .background(AppColors.success)
                        .cornerRadius(12)
                    }
                } else {
                    Button(action: {
                        viewModel.pauseSession()
                    }) {
                        HStack {
                            Image(systemName: "pause.fill")
                            Text("Duraklat")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 120)
                        .background(AppColors.warning)
                        .cornerRadius(12)
                    }
                    
                    Button(action: {
                        viewModel.resumeSession()
                    }) {
                        HStack {
                            Image(systemName: "play.fill")
                            Text("Devam Et")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(width: 120)
                        .background(AppColors.primary)
                        .cornerRadius(12)
                    }
                }
            }
            
            // Skip button
            if viewModel.isActive {
                Button(action: {
                    viewModel.skipSession()
                }) {
                    Text("Atla")
                        .foregroundColor(AppColors.secondaryText)
                        .font(.subheadline)
                }
                .padding(.top, 8)
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.1), radius: 12, x: 0, y: 4)
    }
}

struct BreathingCircle: View {
    let phase: BreathingPhase
    let color: Color
    @State private var scale: CGFloat = 1.0
    
    var body: some View {
        Circle()
            .fill(color.opacity(0.2))
            .overlay(
                Circle()
                    .stroke(color, lineWidth: 4)
            )
            .scaleEffect(scale)
            .animation(
                .easeInOut(duration: getPhaseDuration())
                .repeatForever(autoreverses: true),
                value: phase
            )
            .onAppear {
                updateScale()
            }
            .onChange(of: phase) { _, _ in
                // Phase değiştiğinde yapılacak işlemler
            }
    }
    
    private func getPhaseDuration() -> Double {
        switch phase {
        case .inhale:
            return 4.0
        case .hold:
            return 4.0
        case .exhale:
            return 6.0
        }
    }
    
    private func updateScale() {
        switch phase {
        case .inhale:
            scale = 1.0
        case .hold:
            scale = 1.2
        case .exhale:
            scale = 0.8
        }
    }
}

#Preview {
    BreathingExerciseCard(viewModel: PauseViewModel())
}
