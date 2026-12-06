import SwiftUI

struct DailyGoalsCard: View {
    @ObservedObject var viewModel: TodayViewModel
    @State private var showingGoalEditor = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "target")
                    .foregroundColor(AppColors.success)
                    .font(.title2)
                Text("Günlük Hedefler")
                    .font(.headline)
                Spacer()
                
                Button(action: {
                    showingGoalEditor = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.title3)
                }
            }
            
            VStack(spacing: 12) {
                GoalRow(
                    title: "Ekran Süresi",
                    current: viewModel.screenTime,
                    target: viewModel.dailyGoal,
                    icon: "iphone",
                    unit: "saat",
                    color: viewModel.progressColor
                )
                
                GoalRow(
                    title: "Mindful Duraklama",
                    current: viewModel.lastPauseTime != nil ? 1 : 0,
                    target: 3,
                    icon: "pause.circle",
                    unit: "kez",
                    color: AppColors.primary
                )
                
                GoalRow(
                    title: "Üretken Zaman",
                    current: viewModel.screenTime * 0.6, // Mock productive time
                    target: viewModel.dailyGoal * 0.7,
                    icon: "brain.head.profile",
                    unit: "saat",
                    color: AppColors.success
                )
            }
            
            // Weekly progress
            HStack {
                Text("Bu hafta:")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
                
                Spacer()
                
                Text("\(Int(viewModel.screenTimePercentage * 100))% hedefe ulaştınız")
                    .font(.caption)
                    .foregroundColor(AppColors.primary)
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $showingGoalEditor) {
            GoalEditorView(viewModel: viewModel)
        }
    }
}

struct GoalRow: View {
    let title: String
    let current: Double
    let target: Double
    let icon: String
    let unit: String
    let color: Color
    
    var progress: Double {
        guard target > 0 else { return 0 }
        return min(current / target, 1.0)
    }
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
                
                Text("\(formatValue(current)) / \(formatValue(target)) \(unit)")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            Spacer()
            
            // Progress indicator
            ZStack {
                Circle()
                    .stroke(AppColors.background, lineWidth: 3)
                    .frame(width: 32, height: 32)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        color,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: progress)
                
                if progress >= 1.0 {
                    Image(systemName: "checkmark")
                        .font(.caption2)
                        .foregroundColor(AppColors.success)
                }
            }
        }
        .padding(.vertical, 4)
    }
    
    private func formatValue(_ value: Double) -> String {
        if unit == "saat" {
            let hours = Int(value) / 3600
            let minutes = Int(value) % 3600 / 60
            return "\(hours)sa \(minutes)dk"
        } else {
            return "\(Int(value))"
        }
    }
}

struct GoalEditorView: View {
    @ObservedObject var viewModel: TodayViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var dailyGoal: Double = 4
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Günlük Ekran Süresi Hedefi")
                        .font(.headline)
                    
                    Text("Günde kaç saat ekran kullanmak istiyorsunuz?")
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    HStack {
                        Slider(value: $dailyGoal, in: 1...12, step: 0.5)
                            .accentColor(AppColors.primary)
                        
                        Text("\(dailyGoal, specifier: "%.1f") saat")
                            .font(.headline)
                            .foregroundColor(AppColors.primary)
                            .frame(width: 80)
                    }
                }
                
                Spacer()
                
                Button("Hedefi Güncelle") {
                    viewModel.updateDailyGoal(dailyGoal * 3600)
                    dismiss()
                }
                .buttonStyle(PlainButtonStyle())
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(AppColors.primary)
                .cornerRadius(12)
            }
            .padding()
            .navigationTitle("Hedef Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            dailyGoal = viewModel.dailyGoal / 3600
        }
    }
}

#Preview {
    DailyGoalsCard(viewModel: TodayViewModel())
}
