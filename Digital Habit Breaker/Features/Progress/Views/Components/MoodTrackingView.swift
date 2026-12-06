import SwiftUI

struct MoodTrackingView: View {
    @ObservedObject var viewModel: ProgressViewModel
    @State private var showingMoodEntry = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "heart.fill")
                    .foregroundColor(AppColors.primary)
                    .font(.title2)
                
                Text("Ruh Hali Takibi")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                Button(action: {
                    showingMoodEntry = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.title3)
                }
            }
            
            if viewModel.weeklyMood.isEmpty {
                EmptyMoodView()
            } else {
                // Weekly mood summary
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Bu Hafta")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Ortalama")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                            
                            HStack(spacing: 4) {
                                Text(getMoodEmoji(for: viewModel.averageMood))
                                    .font(.title3)
                                
                                Text(String(format: "%.1f", viewModel.averageMood))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(AppColors.primary)
                            }
                        }
                    }
                    
                    // Mood entries
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.weeklyMood.sorted(by: { $0.timestamp > $1.timestamp })) { entry in
                            MoodEntryRow(entry: entry)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
        .sheet(isPresented: $showingMoodEntry) {
            MoodEntryView(viewModel: viewModel)
        }
    }
    
    private func getMoodEmoji(for average: Double) -> String {
        switch average {
        case 1.0..<2.0: return "😢"
        case 2.0..<3.0: return "😔"
        case 3.0..<4.0: return "😐"
        case 4.0..<5.0: return "😊"
        case 5.0: return "😄"
        default: return "😐"
        }
    }
}

struct MoodEntryRow: View {
    let entry: MoodEntry
    
    var body: some View {
        HStack {
            Text(entry.mood.emoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.mood.description)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.text)
                
                if !entry.notes.isEmpty {
                    Text(entry.notes)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            Text(entry.timestamp, style: .date)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
        .padding()
        .background(AppColors.background)
        .cornerRadius(8)
    }
}

struct EmptyMoodView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Henüz ruh hali girişi yapmadınız")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
            
            Text("Günlük ruh halinizi takip edin!")
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    MoodTrackingView(viewModel: ProgressViewModel())
}
