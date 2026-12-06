import SwiftUI

struct CurrentGoalsView: View {
    @ObservedObject var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Mevcut Hedefler")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                Text("\(viewModel.currentGoals.count) aktif")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            if viewModel.currentGoals.isEmpty {
                EmptyGoalsView()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.currentGoals) { goal in
                        GoalCard(goal: goal, viewModel: viewModel)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct GoalCard: View {
    let goal: ProgressGoal
    @ObservedObject var viewModel: ProgressViewModel
    @State private var showingProgressEditor = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: goal.category.icon)
                    .foregroundColor(AppColors.primary)
                    .font(.title3)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.text)
                    
                    Text(goal.description)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                Button(action: {
                    showingProgressEditor = true
                }) {
                    Image(systemName: "pencil.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.title3)
                }
            }
            
            // Progress bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("İlerleme")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Spacer()
                    
                    Text("\(goal.formattedCurrent) / \(goal.formattedTarget)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.primary)
                }
                
                ProgressBar(
                    progress: goal.progress,
                    color: goal.isCompleted ? AppColors.success : AppColors.primary
                )
            }
            
            // Goal info
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Zaman Aralığı")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(goal.timeframe.displayName)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(AppColors.text)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Kategori")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(goal.category.displayName)
                        .font(.caption)
                        .foregroundColor(AppColors.text)
                }
            }
            
            // Completion status
            if goal.isCompleted {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppColors.success)
                    Text("Hedef tamamlandı!")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.success)
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(AppColors.background)
        .cornerRadius(12)
        .sheet(isPresented: $showingProgressEditor) {
            GoalProgressEditorView(goal: goal, viewModel: viewModel)
        }
    }
}

#Preview {
    CurrentGoalsView(viewModel: ProgressViewModel())
}
