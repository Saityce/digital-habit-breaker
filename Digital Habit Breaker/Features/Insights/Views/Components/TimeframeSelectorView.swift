import SwiftUI

struct TimeframeSelectorView: View {
    @ObservedObject var viewModel: InsightsViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Zaman Aralığı")
                .font(.headline)
                .foregroundColor(AppColors.text)
            
            HStack(spacing: 12) {
                ForEach(Timeframe.allCases, id: \.self) { timeframe in
                    TimeframeButton(
                        timeframe: timeframe,
                        isSelected: viewModel.selectedTimeframe == timeframe,
                        action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                viewModel.selectedTimeframe = timeframe
                            }
                            viewModel.loadInsightsData()
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct TimeframeButton: View {
    let timeframe: Timeframe
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(timeframe.rawValue)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : AppColors.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    isSelected ? AppColors.primary : AppColors.primary.opacity(0.1)
                )
                .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    TimeframeSelectorView(viewModel: InsightsViewModel())
}
