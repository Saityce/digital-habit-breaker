import SwiftUI

struct PauseView: View {
    @StateObject private var viewModel = PauseViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Breathing Exercise Card
                    BreathingExerciseCard(viewModel: viewModel)
                    
                    // Session Stats
                    SessionStatsCard(viewModel: viewModel)
                    
                    // Breathing Pattern Settings
                    BreathingPatternCard(viewModel: viewModel)
                    
                    // Alternative Activities
                    AlternativeActivitiesCard(viewModel: viewModel)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Mindful Duraklama")
            .sheet(isPresented: $viewModel.showingCelebration) { CelebrationView(viewModel: viewModel) }
            .sheet(isPresented: $viewModel.showingAlternatives) { AlternativeActivitiesView(viewModel: AlternativesViewModel()) }
        }
    }
}

#Preview {
    PauseView()
}
