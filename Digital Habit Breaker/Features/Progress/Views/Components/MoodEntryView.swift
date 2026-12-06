import SwiftUI

struct MoodEntryView: View {
    @ObservedObject var viewModel: ProgressViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMood: MoodLevel = .neutral
    @State private var notes = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Mood selection
                VStack(alignment: .leading, spacing: 16) {
                    Text("Bugün kendinizi nasıl hissediyorsunuz?")
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                        .multilineTextAlignment(.center)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(MoodLevel.allCases, id: \.self) { mood in
                            MoodSelectionButton(
                                mood: mood,
                                isSelected: selectedMood == mood,
                                action: {
                                    selectedMood = mood
                                }
                            )
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                
                // Notes
                VStack(alignment: .leading, spacing: 12) {
                    Text("Notlar (İsteğe bağlı)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.text)
                    
                    TextField("Bugün nasıl geçti? Neler yaşadınız?", text: $notes, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                
                Spacer()
                
                // Save button
                Button(action: {
                    saveMoodEntry()
                }) {
                    HStack {
                        Image(systemName: "heart.fill")
                        Text("Ruh Halini Kaydet")
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(AppColors.primary)
                    .cornerRadius(12)
                }
            }
            .padding()
            .background(AppColors.background)
            .navigationTitle("Ruh Hali Girişi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveMoodEntry() {
        viewModel.addMoodEntry(mood: selectedMood, notes: notes)
        dismiss()
    }
}

#Preview {
    MoodEntryView(viewModel: ProgressViewModel())
}
