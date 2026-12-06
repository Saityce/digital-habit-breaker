import SwiftUI

struct CustomTimeEditorView: View {
    @Binding var times: [NotificationTime]
    @Environment(\.dismiss) private var dismiss
    @State private var newHour = 9
    @State private var newMinute = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Current times
                if !times.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Mevcut Zamanlar")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        ForEach(times.indices, id: \.self) { index in
                            HStack {
                                Text(times[index].timeString)
                                    .font(.subheadline)
                                    .foregroundColor(AppColors.text)
                                
                                Spacer()
                                
                                Button(action: {
                                    times.remove(at: index)
                                }) {
                                    Image(systemName: "trash.fill")
                                        .foregroundColor(.red)
                                }
                            }
                            .padding()
                            .background(AppColors.background)
                            .cornerRadius(8)
                        }
                    }
                }
                
                // Add new time
                VStack(alignment: .leading, spacing: 12) {
                    Text("Yeni Zaman Ekle")
                        .font(.headline)
                        .foregroundColor(AppColors.text)
                    
                    HStack {
                        Picker("Saat", selection: $newHour) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text("\(hour)").tag(hour)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(width: 80)
                        
                        Text(":")
                            .font(.title2)
                            .foregroundColor(AppColors.text)
                        
                        Picker("Dakika", selection: $newMinute) {
                            ForEach(0..<60, id: \.self) { minute in
                                Text(String(format: "%02d", minute)).tag(minute)
                            }
                        }
                        .pickerStyle(WheelPickerStyle())
                        .frame(width: 80)
                    }
                    
                    Button(action: {
                        let newTime = NotificationTime(hour: newHour, minute: newMinute)
                        if !times.contains(newTime) {
                            times.append(newTime)
                            times.sort { $0.hour < $1.hour || ($0.hour == $1.hour && $0.minute < $1.minute) }
                        }
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Zaman Ekle")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(AppColors.primary)
                        .cornerRadius(8)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Özel Zamanlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tamam") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    CustomTimeEditorView(times: .constant([
        NotificationTime(hour: 10, minute: 30),
        NotificationTime(hour: 14, minute: 0)
    ]))
}
