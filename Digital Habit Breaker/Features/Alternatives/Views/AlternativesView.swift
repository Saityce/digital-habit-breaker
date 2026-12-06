import SwiftUI

struct AlternativesView: View {
    @StateObject private var viewModel = AlternativesViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Daily Challenge
                    if let challenge = viewModel.dailyChallenge {
                        DailyChallengeCard(challenge: challenge)
                    }
                    
                    // Category Selector
                    CategorySelectorView(viewModel: viewModel)
                    
                    // Activity List
                    ActivityListView(viewModel: viewModel)
                    
                    // Analytics Summary
                    AnalyticsSummaryView(viewModel: viewModel)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Alternatif Aktiviteler")
            .onAppear {
                // View görünür olduğunda veri yükle
                viewModel.loadCompletedActivities()
                viewModel.generateDailyChallenge()
                viewModel.loadAnalytics()
            }
            .refreshable {
                viewModel.loadActivities()
            }
            .sheet(isPresented: $viewModel.showingCompletion) {
                ChallengeCompletionView(challenge: viewModel.dailyChallenge)
            }
        }
    }
}

#Preview {
    AlternativesView()
}
