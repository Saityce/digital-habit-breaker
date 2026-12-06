import SwiftUI

struct GoalProgressEditorView: View {
    let goal: ProgressGoal
    @ObservedObject var viewModel: ProgressViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var progress: Double = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Goal info
                VStack(alignment: .leading, spacing: 12) {
                    Text(goal.title)
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    
                    Text(goal.description)
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                    
                    HStack {
                        Text("Hedef:")
                            .font(.subheadline)
                            .foregroundColor(AppColors.text)
                        
                        Text(goal.formattedTarget)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.primary)
                    }
                }
                .padding()
                .background(AppColors.background)
                .cornerRadius(12)
                
                // Progress slider
                VStack(alignment: .leading, spacing: 12) {
                    Text("İlerleme")
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    
                    HStack {
                        Text("0")
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                        
                        Slider(value: $progress, in: 0...goal.target, step: 1)
                            .accentColor(AppColors.primary)
                        
                        Text(goal.formattedTarget)
                            .font(.caption)
                            .foregroundColor(AppColors.secondaryText)
                    }
                    
                    HStack {
                        Text("Mevcut:")
                            .font(.subheadline)
                            .foregroundColor(AppColors.text)
                        
                        Spacer()
                        
                        Text(formatProgressValue())
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.primary)
                    }
                }
                .padding()
                .background(AppColors.background)
                .cornerRadius(12)
                
                // Progress bar
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("İlerleme Oranı")
                            .font(.subheadline)
                            .foregroundColor(AppColors.text)
                        
                        Spacer()
                        
                        Text("\(Int((progress / goal.target) * 100))%")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.primary)
                    }
                    
                    ProgressBar(
                        progress: progress / goal.target,
                        color: AppColors.primary
                    )
                }
                .padding()
                .background(AppColors.background)
                .cornerRadius(12)
                
                Spacer()
                
                // Save button
                Button(action: {
                    viewModel.updateGoalProgress(goal, progress: progress)
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("İlerlemeyi Kaydet")
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.primary)
                    .cornerRadius(12)
                }
                .disabled(progress < 0)
            }
            .padding()
            .navigationTitle("İlerleme Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                progress = goal.current
            }
        }
    }
    
    private func formatProgressValue() -> String {
        switch goal.category {
        case .screenTime:
            let hours = Int(progress) / 3600
            let minutes = Int(progress) % 3600 / 60
            return "\(hours)sa \(minutes)dk"
        default:
            return "\(Int(progress))"
        }
    }
}

#Preview {
    GoalProgressEditorView(
        goal: ProgressGoal(
            title: "Günlük Ekran Süresi",
            description: "4 saat altında tutun",
            target: 4 * 3600,
            current: 2.5 * 3600,
            timeframe: .daily,
            category: .screenTime,
            createdAt: Date()
        ),
        viewModel: ProgressViewModel()
    )
}
