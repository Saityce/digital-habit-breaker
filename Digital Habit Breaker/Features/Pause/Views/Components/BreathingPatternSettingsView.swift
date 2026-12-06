import SwiftUI

struct BreathingPatternSettingsView: View {
    @ObservedObject var viewModel: PauseViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var inhale: Double = 4
    @State private var hold: Double = 4
    @State private var exhale: Double = 6
    @State private var cycles: Double = 5
    
    var body: some View {
        NavigationView {
            Form {
                Section("Nefes Alma (s)") {
                    Slider(value: $inhale, in: 2...8, step: 1)
                    HStack { Spacer(); Text("\(Int(inhale)) sn").foregroundColor(AppColors.primary) }
                }
                Section("Tutma (s)") {
                    Slider(value: $hold, in: 0...8, step: 1)
                    HStack { Spacer(); Text("\(Int(hold)) sn").foregroundColor(AppColors.primary) }
                }
                Section("Nefes Verme (s)") {
                    Slider(value: $exhale, in: 2...10, step: 1)
                    HStack { Spacer(); Text("\(Int(exhale)) sn").foregroundColor(AppColors.primary) }
                }
                Section("Döngü Sayısı") {
                    Slider(value: $cycles, in: 1...10, step: 1)
                    HStack { Spacer(); Text("\(Int(cycles))").foregroundColor(AppColors.primary) }
                }
                Section("Tahmini Toplam Süre") {
                    HStack {
                        Spacer()
                        // Alt ifadeye bölerek derleyici yükünü azalt
                        let totalSeconds = Int((inhale + hold + exhale) * cycles)
                        Text("\(totalSeconds) sn")
                            .fontWeight(.semibold)
                            .foregroundColor(AppColors.text)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Patern Ayarları")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("İptal") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kaydet") {
                        viewModel.updateBreathingPattern(
                            inhale: inhale,
                            hold: hold,
                            exhale: exhale,
                            cycles: Int(cycles)
                        )
                        dismiss()
                    }
                }
            }
            .onAppear {
                inhale = viewModel.inhaleTime
                hold = viewModel.holdTime
                exhale = viewModel.exhaleTime
                cycles = Double(viewModel.cycles)
            }
        }
    }
}

#Preview {
    BreathingPatternSettingsView(viewModel: PauseViewModel())
}
