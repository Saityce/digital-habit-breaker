import SwiftUI

struct HabitPatternsView: View {
    @ObservedObject var viewModel: InsightsViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(AppColors.success)
                    .font(.title2)
                Text("Alışkanlık Paternleri")
                    .font(.headline)
                Spacer()
            }
            
            if viewModel.habitPatterns.isEmpty {
                EmptyHabitPatternsView()
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.habitPatterns) { pattern in
                        HabitPatternCard(pattern: pattern)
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

struct HabitPatternCard: View {
    let pattern: HabitPattern
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(pattern.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.text)
                    
                    Text(pattern.description)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isExpanded.toggle()
                    }
                }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(AppColors.primary)
                        .font(.caption)
                }
            }
            
            // Stats row
            HStack(spacing: 16) {
                StatBadge(
                    title: "Sıklık",
                    value: pattern.frequency,
                    color: AppColors.primary
                )
                
                StatBadge(
                    title: "Süre",
                    value: pattern.formattedDuration,
                    color: AppColors.warning
                )
                
                StatBadge(
                    title: "Başarı",
                    value: pattern.successRatePercentage,
                    color: pattern.successRate > 0.6 ? AppColors.success : AppColors.warning
                )
            }
            
            // Expanded content
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Öneri")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        
                        Text(pattern.recommendation)
                            .font(.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                            .padding()
                            .background(AppColors.primary.opacity(0.1))
                            .cornerRadius(8)
                    }
                    
                    // Success rate visualization
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Başarı Oranı")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                            
                            Spacer()
                            
                            Text(pattern.successRatePercentage)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(pattern.successRate > 0.6 ? AppColors.success : AppColors.warning)
                        }
                        
                        ProgressBar(
                            progress: pattern.successRate,
                            color: pattern.successRate > 0.6 ? AppColors.success : AppColors.warning
                        )
                    }
                }
            }
        }
        .padding()
        .background(AppColors.background)
        .cornerRadius(12)
    }
}

struct StatBadge: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption2)
                .foregroundColor(AppColors.secondaryText)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct EmptyHabitPatternsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "brain.head.profile")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Henüz alışkanlık paterni tespit edilmedi")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Daha fazla veri toplandıkça paternler otomatik olarak tespit edilecek")
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
}

#Preview {
    HabitPatternsView(viewModel: InsightsViewModel())
}
