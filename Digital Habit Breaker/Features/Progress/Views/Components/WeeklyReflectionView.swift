import SwiftUI

struct WeeklyReflectionView: View {
    @ObservedObject var viewModel: ProgressViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(AppColors.warning)
                    .font(.title2)
                
                Text("Haftalık Yansıma")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                Button(action: {
                    viewModel.createWeeklyReflection()
                }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.title3)
                }
            }
            
            if let reflection = viewModel.weeklyReflection {
                WeeklyReflectionCard(reflection: reflection)
            } else {
                EmptyReflectionView()
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct WeeklyReflectionCard: View {
    let reflection: WeeklyReflection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Week info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hafta")
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(formatWeekDate(reflection.weekStart))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.text)
                }
                
                Spacer()
                
                Text("Tamamlandı")
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppColors.success)
                    .cornerRadius(8)
            }
            
            // Stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                StatItem(
                    icon: "target",
                    value: "\(reflection.goalsCompleted)",
                    label: "Tamamlanan Hedefler",
                    color: AppColors.success
                )
                
                StatItem(
                    icon: "flame.fill",
                    value: "\(reflection.streak)",
                    label: "Mevcut Seri",
                    color: AppColors.warning
                )
                
                StatItem(
                    icon: "heart.fill",
                    value: String(format: "%.1f", reflection.mood),
                    label: "Ortalama Ruh Hali",
                    color: AppColors.primary
                )
                
                StatItem(
                    icon: "calendar",
                    value: formatDate(reflection.createdAt),
                    label: "Oluşturulma",
                    color: AppColors.secondaryText
                )
            }
            
            // Notes
            if !reflection.notes.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notlar")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.text)
                    
                    Text(reflection.notes)
                        .font(.subheadline)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.leading)
                }
                .padding()
                .background(AppColors.background)
                .cornerRadius(8)
            }
        }
        .padding()
        .background(AppColors.background)
        .cornerRadius(12)
    }
    
    private func formatWeekDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM"
        return formatter.string(from: date)
    }
}

// StatItem struct'ı ChallengeCompletionView.swift'te tanımlandı

struct EmptyReflectionView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "book")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Henüz haftalık yansıma yapmadınız")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Haftalık yansıma yaparak ilerlemenizi değerlendirin!")
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    WeeklyReflectionView(viewModel: ProgressViewModel())
}
