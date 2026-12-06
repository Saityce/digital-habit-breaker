import SwiftUI

struct BreathingPatternCard: View {
    @ObservedObject var viewModel: PauseViewModel
    @State private var showingSettings = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "slider.horizontal.3")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                Text("Nefes Paterni")
                    .font(.headline)
                Spacer()
                
                Button(action: {
                    showingSettings = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.title3)
                }
            }
            
            // Current pattern display
            VStack(spacing: 12) {
                HStack {
                    Text("Mevcut Patern:")
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    Spacer()
                }
                
                HStack(spacing: 20) {
                    PatternPhase(
                        title: "Nefes Al",
                        time: viewModel.inhaleTime,
                        color: AppColors.success
                    )
                    
                    PatternPhase(
                        title: "Tut",
                        time: viewModel.holdTime,
                        color: AppColors.warning
                    )
                    
                    PatternPhase(
                        title: "Nefes Ver",
                        time: viewModel.exhaleTime,
                        color: AppColors.primary
                    )
                }
                
                HStack {
                    Text("Döngü Sayısı:")
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Spacer()
                    
                    Text("\(viewModel.cycles)")
                        .font(.headline)
                        .foregroundColor(AppColors.primary)
                }
                
                HStack {
                    Text("Toplam Süre:")
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Spacer()
                    
                    Text(viewModel.formattedTotalTime)
                        .font(.headline)
                        .foregroundColor(AppColors.primary)
                }
            }
            
            // Quick presets
            VStack(alignment: .leading, spacing: 12) {
                Text("Hızlı Ayarlar:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                
                HStack(spacing: 12) {
                    PresetButton(
                        title: "4-4-6",
                        description: "Klasik",
                        action: { viewModel.updateBreathingPattern(inhale: 4, hold: 4, exhale: 6, cycles: 5) }
                    )
                    
                    PresetButton(
                        title: "4-7-8",
                        description: "Sakinleştirici",
                        action: { viewModel.updateBreathingPattern(inhale: 4, hold: 7, exhale: 8, cycles: 4) }
                    )
                    
                    PresetButton(
                        title: "5-5-5",
                        description: "Dengeli",
                        action: { viewModel.updateBreathingPattern(inhale: 5, hold: 5, exhale: 5, cycles: 6) }
                    )
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $showingSettings) {
            BreathingPatternSettingsView(viewModel: viewModel)
        }
    }
}

struct PatternPhase: View {
    let title: String
    let time: TimeInterval
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
            
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text("\(Int(time))")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(color)
            }
        }
    }
}

struct PresetButton: View {
    let title: String
    let description: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.primary)
                
                Text(description)
                    .font(.caption2)
                    .foregroundColor(AppColors.secondaryText)
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(AppColors.primary.opacity(0.1))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    BreathingPatternCard(viewModel: PauseViewModel())
}
