import SwiftUI

struct TodayView: View {
    @StateObject private var viewModel = TodayViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Permission Request Card
                    if !viewModel.screenTimeService.isAuthorized {
                        PermissionRequestCard(viewModel: viewModel)
                    }
                    
                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        ErrorCard(message: errorMessage)
                    }
                    
                    // Greeting Card
                    GreetingCard(message: viewModel.greetingMessage)
                    
                    // Screen Time Summary
                    ScreenTimeCard(viewModel: viewModel)
                    
                    // Tip of the Day
                    TipOfTheDayCard(tip: viewModel.tipOfTheDay)
                    
                    // Most Used Apps
                    if !viewModel.mostUsedApps.isEmpty {
                        MostUsedAppsCard(apps: viewModel.mostUsedApps)
                    }
                    
                    // Mindful Pause Trigger
                    MindfulPauseCard(viewModel: viewModel)
                    
                    // Daily Goals
                    DailyGoalsCard(viewModel: viewModel)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Bugün")
            .refreshable {
                viewModel.refreshData()
            }
        }
    }
}

#Preview {
    TodayView()
}
