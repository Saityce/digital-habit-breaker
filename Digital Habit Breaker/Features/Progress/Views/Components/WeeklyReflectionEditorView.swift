import SwiftUI

struct WeeklyReflectionEditorView: View {
    @ObservedObject var viewModel: ProgressViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var reflectionNotes = ""
    @State private var selectedMood: MoodLevel = .neutral
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Weekly summary
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Bu Haftanın Özeti")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        HStack {
                            ReflectionSummaryCard(
                                title: "Tamamlanan Hedefler",
                                value: "\(viewModel.completedGoals.filter { viewModel.isInCurrentWeek($0.createdAt) }.count)",
                                icon: "target",
                                color: AppColors.success
                            )
                            
                            ReflectionSummaryCard(
                                title: "Mevcut Seri",
                                value: "\(viewModel.currentStreak)",
                                icon: "flame.fill",
                                color: AppColors.warning
                            )
                        }
                        
                        HStack {
                            ReflectionSummaryCard(
                                title: "Ortalama Ruh Hali",
                                value: String(format: "%.1f", viewModel.averageMood),
                                icon: "heart.fill",
                                color: AppColors.primary
                            )
                            
                            ReflectionSummaryCard(
                                title: "Bu Hafta",
                                value: "\(viewModel.weeklyStreak)/7",
                                icon: "calendar",
                                color: AppColors.success
                            )
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                    
                    // Mood selection
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Bu Hafta Kendinizi Nasıl Hissettiniz?")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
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
                    
                    // Reflection prompts
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Haftalık Yansıma")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        ForEach(viewModel.reflectionPrompts, id: \.self) { prompt in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(prompt)
                                    .font(.subheadline)
                                    .foregroundColor(AppColors.text)
                                    .multilineTextAlignment(.leading)
                                
                                TextField("Notlarınızı buraya yazın...", text: $reflectionNotes, axis: .vertical)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .lineLimit(3...6)
                            }
                            .padding(.vertical, 8)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                    
                    // Save button
                    Button(action: {
                        saveReflection()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Yansımayı Kaydet")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(AppColors.primary)
                        .cornerRadius(12)
                    }
                    .disabled(reflectionNotes.isEmpty)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Haftalık Yansıma")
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
    
    private func saveReflection() {
        // Add mood entry
        viewModel.addMoodEntry(mood: selectedMood, notes: reflectionNotes)
        
        // Update weekly reflection
        if var reflection = viewModel.weeklyReflection {
            reflection.notes = reflectionNotes
            viewModel.weeklyReflection = reflection
        }
        
        dismiss()
    }
}

struct ReflectionSummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(AppColors.text)
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct MoodSelectionButton: View {
    let mood: MoodLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(mood.emoji)
                    .font(.title)
                
                Text(mood.description)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white : AppColors.text)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? AppColors.primary : AppColors.background)
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    WeeklyReflectionEditorView(viewModel: ProgressViewModel())
}
