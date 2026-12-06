import SwiftUI

struct ProgressGoalEditorView: View {
    @ObservedObject var viewModel: ProgressViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var target = 1.0
    @State private var selectedTimeframe = GoalTimeframe.daily
    @State private var selectedCategory = GoalCategory.screenTime
    
    var body: some View {
        NavigationView {
            Form {
                Section("Hedef Bilgileri") {
                    TextField("Başlık", text: $title)
                    TextField("Açıklama", text: $description)
                }
                
                Section("Hedef Değeri") {
                    HStack {
                        Text("Hedef")
                        Spacer()
                        Text(formatTargetValue())
                            .foregroundColor(AppColors.primary)
                            .fontWeight(.semibold)
                    }
                    
                    Slider(value: $target, in: 0.1...10.0, step: 0.1)
                }
                
                Section("Zaman Aralığı") {
                    Picker("Zaman Aralığı", selection: $selectedTimeframe) {
                        ForEach(GoalTimeframe.allCases, id: \.self) { timeframe in
                            Text(timeframe.displayName).tag(timeframe)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section("Kategori") {
                    Picker("Kategori", selection: $selectedCategory) {
                        ForEach(GoalCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
            }
            .navigationTitle("Yeni Hedef")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        saveGoal()
                    }
                    .disabled(title.isEmpty || description.isEmpty)
                }
            }
        }
    }
    
    private func formatTargetValue() -> String {
        switch selectedCategory {
        case .screenTime:
            let hours = Int(target)
            let minutes = Int((target - Double(hours)) * 60)
            return "\(hours)sa \(minutes)dk"
        default:
            return "\(Int(target))"
        }
    }
    
    private func saveGoal() {
        let targetValue: Double
        switch selectedCategory {
        case .screenTime:
            targetValue = target * 3600 // Convert hours to seconds
        default:
            targetValue = target
        }
        
        viewModel.createGoal(
            title: title,
            description: description,
            target: targetValue,
            timeframe: selectedTimeframe,
            category: selectedCategory
        )
        
        dismiss()
    }
}

#Preview {
    ProgressGoalEditorView(viewModel: ProgressViewModel())
}
