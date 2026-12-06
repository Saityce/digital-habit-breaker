import SwiftUI
import Charts

struct UsageChartView: View {
    @ObservedObject var viewModel: InsightsViewModel
    @State private var selectedChartType: ChartType = .bar
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Kullanım Grafiği")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                // Chart type selector
                Picker("Chart Type", selection: $selectedChartType) {
                    ForEach(ChartType.allCases, id: \.self) { type in
                        Image(systemName: type.icon)
                            .tag(type)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 120)
            }
            
            if viewModel.usageData.isEmpty {
                EmptyChartView()
            } else {
                Chart {
                    ForEach(viewModel.usageData) { dataPoint in
                        if selectedChartType == .bar {
                            BarMark(
                                x: .value("Tarih", formatXAxis(dataPoint.date)),
                                y: .value("Süre", dataPoint.screenTime / 3600) // Convert to hours
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.primary, AppColors.primary.opacity(0.7)],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .cornerRadius(4)
                        } else {
                            LineMark(
                                x: .value("Tarih", formatXAxis(dataPoint.date)),
                                y: .value("Süre", dataPoint.screenTime / 3600)
                            )
                            .foregroundStyle(AppColors.primary)
                            .lineStyle(StrokeStyle(lineWidth: 3))
                            
                            AreaMark(
                                x: .value("Tarih", formatXAxis(dataPoint.date)),
                                y: .value("Süre", dataPoint.screenTime / 3600)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppColors.primary.opacity(0.3), AppColors.primary.opacity(0.1)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        }
                    }
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let doubleValue = value.as(Double.self) {
                                Text("\(Int(doubleValue))s")
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks { value in
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(formatXAxis(date))
                                    .font(.caption)
                                    .foregroundColor(AppColors.secondaryText)
                            }
                        }
                    }
                }
                .chartYScale(domain: 0...(getMaxValue() + 1))
            }
            
            // Chart legend
            HStack(spacing: 16) {
                LegendItem(
                    color: AppColors.primary,
                    label: "Ekran Süresi"
                )
                
                if selectedChartType == .line {
                    LegendItem(
                        color: AppColors.primary.opacity(0.3),
                        label: "Alan"
                    )
                }
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
    
    private func formatXAxis(_ date: Date) -> String {
        switch viewModel.selectedTimeframe {
        case .daily:
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return formatter.string(from: date)
        case .weekly:
            let formatter = DateFormatter()
            formatter.dateFormat = "EE"
            formatter.locale = Locale(identifier: "tr_TR")
            return formatter.string(from: date)
        case .monthly:
            let formatter = DateFormatter()
            formatter.dateFormat = "dd/MM"
            return formatter.string(from: date)
        }
    }
    
    private func getMaxValue() -> Double {
        guard !viewModel.usageData.isEmpty else { return 0 }
        return viewModel.usageData.map { $0.screenTime / 3600 }.max() ?? 0
    }
}

enum ChartType: CaseIterable {
    case bar
    case line
    
    var icon: String {
        switch self {
        case .bar:
            return "chart.bar.fill"
        case .line:
            return "chart.line.uptrend.xyaxis"
        }
    }
}

struct LegendItem: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
            
            Text(label)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
    }
}

struct EmptyChartView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "chart.bar.xaxis")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Veri bulunamadı")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
        }
        .frame(height: 200)
    }
}

#Preview {
    UsageChartView(viewModel: InsightsViewModel())
}
