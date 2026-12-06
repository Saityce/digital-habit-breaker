import SwiftUI

struct ProgressView: View {
    @StateObject private var viewModel = ProgressViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Motivational Message
                    MotivationalMessageCard(message: viewModel.currentMotivationalMessage)
                    
                    // Progress Rings
                    ProgressRingsView(viewModel: viewModel)
                    
                    // Current Goals
                    CurrentGoalsView(viewModel: viewModel)
                    
                    // Streaks
                    StreaksView(viewModel: viewModel)
                    
                    // Achievements
                    AchievementsView(viewModel: viewModel)
                    
                    // Mood Tracking
                    MoodTrackingView(viewModel: viewModel)
                    
                    // Weekly Reflection
                    WeeklyReflectionView(viewModel: viewModel)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("İlerleme")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showingGoalEditor = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(AppColors.primary)
                    }
                }
            }
            .refreshable {
                viewModel.loadProgressData()
            }
            .sheet(isPresented: $viewModel.showingGoalEditor) {
                ProgressGoalEditorView(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showingAchievement) {
                if let achievement = viewModel.recentAchievement {
                    AchievementUnlockedView(achievement: achievement)
                }
            }
            .sheet(isPresented: $viewModel.showingReflection) {
                WeeklyReflectionEditorView(viewModel: viewModel)
            }
        }
    }
}

#Preview {
    ProgressView()
}
