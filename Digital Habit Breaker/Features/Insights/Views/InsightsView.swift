import SwiftUI
import Charts

struct InsightsView: View {
    @StateObject private var viewModel = InsightsViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Timeframe Selector
                    TimeframeSelectorView(viewModel: viewModel)
                    
                    if viewModel.isLoading {
                        LoadingView()
                    } else {
                        // Summary Cards
                        SummaryCardsView(viewModel: viewModel)
                        
                        // Usage Chart
                        UsageChartView(viewModel: viewModel)
                        
                        // Peak Usage Analysis
                        PeakUsageView(viewModel: viewModel)
                        
                        // Habit Patterns
                        HabitPatternsView(viewModel: viewModel)
                    }
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("İçgörüler")
            .refreshable {
                viewModel.refreshData()
            }
        }
    }
}

#Preview {
    InsightsView()
}
