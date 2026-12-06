import SwiftUI

struct NotificationSettingsView: View {
    @StateObject private var notificationService = NotificationService()
    @State private var showingPermissionRequest = false
    @State private var showingCustomTimeEditor = false
    
    var body: some View {
        NavigationView {
            List {
                // Authorization Section
                Section {
                    HStack {
                        Image(systemName: "bell.badge")
                            .foregroundColor(AppColors.primary)
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Bildirim İzinleri")
                                .font(.headline)
                                .foregroundColor(AppColors.text)
                            
                            Text(notificationService.isAuthorized ? "Bildirimler etkin" : "Bildirimler devre dışı")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        
                        Spacer()
                        
                        if !notificationService.isAuthorized {
                            Button("İzin Ver") {
                                showingPermissionRequest = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Genel")
                }
                
                // Daily Notifications Section
                Section {
                    NotificationToggleRow(
                        title: "Sabah Hedefi",
                        subtitle: "Güne başlarken günlük hedef belirleme",
                        icon: "sunrise.fill",
                        color: AppColors.warning,
                        isOn: $notificationService.notificationPreferences.morningIntention
                    )
                    
                    NotificationToggleRow(
                        title: "Öğle Kontrolü",
                        subtitle: "Gün ortasında ekran süresi kontrolü",
                        icon: "sun.max.fill",
                        color: AppColors.warning,
                        isOn: $notificationService.notificationPreferences.middayCheckIn
                    )
                    
                    NotificationToggleRow(
                        title: "Akşam Yansıması",
                        subtitle: "Günü değerlendirme ve yarın için planlama",
                        icon: "moon.fill",
                        color: AppColors.primary,
                        isOn: $notificationService.notificationPreferences.eveningReflection
                    )
                } header: {
                    Text("Günlük Bildirimler")
                } footer: {
                    Text("Bu bildirimler günlük rutinlerinizi destekler ve ekran sürenizi yönetmenize yardımcı olur.")
                }
                
                // Mindful Pause Section
                Section {
                    NotificationToggleRow(
                        title: "Mindful Duraklama Tetikleyicileri",
                        subtitle: "Gün boyunca mindful duraklama hatırlatıcıları",
                        icon: "pause.circle.fill",
                        color: AppColors.success,
                        isOn: $notificationService.notificationPreferences.mindfulPauseTriggers
                    )
                    
                    if notificationService.notificationPreferences.mindfulPauseTriggers {
                        HStack {
                            Text("Özel Zamanlar")
                                .font(.subheadline)
                                .foregroundColor(AppColors.text)
                            
                            Spacer()
                            
                            Button("Düzenle") {
                                showingCustomTimeEditor = true
                            }
                            .buttonStyle(.bordered)
                        }
                        
                        // Display custom times
                        ForEach(notificationService.notificationPreferences.customMindfulPauseTimes) { time in
                            HStack {
                                Image(systemName: "clock.fill")
                                    .foregroundColor(AppColors.primary)
                                    .font(.caption)
                                
                                Text(time.timeString)
                                    .font(.subheadline)
                                    .foregroundColor(AppColors.text)
                                
                                Spacer()
                            }
                        }
                    }
                } header: {
                    Text("Mindful Duraklama")
                } footer: {
                    Text("Mindful duraklama hatırlatıcıları gün boyunca ekranınızdan uzaklaşmanıza yardımcı olur.")
                }
                
                // Smart Notifications Section
                Section {
                    NotificationToggleRow(
                        title: "Ekran Süresi Uyarıları",
                        subtitle: "Günlük hedefinize yaklaştığınızda uyarılar",
                        icon: "iphone",
                        color: AppColors.primary,
                        isOn: $notificationService.notificationPreferences.screenTimeAlerts
                    )
                    
                    NotificationToggleRow(
                        title: "Seri Hatırlatıcıları",
                        subtitle: "Aktif serinizi korumak için hatırlatıcılar",
                        icon: "flame.fill",
                        color: AppColors.warning,
                        isOn: $notificationService.notificationPreferences.streakReminders
                    )
                    
                    NotificationToggleRow(
                        title: "Hedef İlerleme Güncellemeleri",
                        subtitle: "Hedeflerinizdeki ilerleme hakkında bilgilendirmeler",
                        icon: "target",
                        color: AppColors.success,
                        isOn: $notificationService.notificationPreferences.goalProgressUpdates
                    )
                } header: {
                    Text("Akıllı Bildirimler")
                } footer: {
                    Text("Bu bildirimler kullanım alışkanlıklarınıza göre otomatik olarak gönderilir.")
                }
                
                // Quiet Hours Section
                Section {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Sessiz Saatler")
                                .font(.subheadline)
                                .foregroundColor(AppColors.text)
                            
                            Text("\(notificationService.notificationPreferences.quietHoursStart.timeString) - \(notificationService.notificationPreferences.quietHoursEnd.timeString)")
                                .font(.caption)
                                .foregroundColor(AppColors.secondaryText)
                        }
                        
                        Spacer()
                        
                        Button("Düzenle") {
                            // Show quiet hours editor
                        }
                        .buttonStyle(.bordered)
                    }
                } header: {
                    Text("Sessiz Saatler")
                } footer: {
                    Text("Bu saatlerde sadece önemli bildirimler gönderilir.")
                }
                
                // Notification Style Section
                Section {
                    NotificationToggleRow(
                        title: "Ses",
                        subtitle: "Bildirim seslerini etkinleştir",
                        icon: "speaker.wave.2.fill",
                        color: AppColors.primary,
                        isOn: $notificationService.notificationPreferences.soundEnabled
                    )
                    
                    NotificationToggleRow(
                        title: "Titreşim",
                        subtitle: "Bildirim titreşimlerini etkinleştir",
                        icon: "iphone.radiowaves.left.and.right",
                        color: AppColors.primary,
                        isOn: $notificationService.notificationPreferences.vibrationEnabled
                    )
                } header: {
                    Text("Bildirim Stili")
                }
                
                // Scheduled Notifications Section
                if !notificationService.scheduledNotifications.isEmpty {
                    Section {
                        ForEach(notificationService.scheduledNotifications) { notification in
                            ScheduledNotificationRow(notification: notification)
                        }
                        
                        Button("Tüm Bildirimleri Temizle") {
                            notificationService.removeAllNotifications()
                        }
                        .foregroundColor(.red)
                    } header: {
                        Text("Zamanlanmış Bildirimler")
                    } footer: {
                        Text("Şu anda \(notificationService.scheduledNotifications.count) bildirim zamanlandı.")
                    }
                }
            }
            .navigationTitle("Bildirim Ayarları")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: notificationService.notificationPreferences) { _, newPreferences in
                // Notification preferences değiştiğinde yapılacak işlemler
                print("Notification preferences güncellendi: \(newPreferences)")
            }
            .alert("Bildirim İzni Gerekli", isPresented: $showingPermissionRequest) {
                Button("İzin Ver") {
                    Task {
                        await notificationService.requestAuthorization()
                    }
                }
                Button("İptal", role: .cancel) { }
            } message: {
                Text("Günlük hatırlatıcılar ve mindful duraklama tetikleyicileri için bildirim iznine ihtiyacımız var.")
            }
            .sheet(isPresented: $showingCustomTimeEditor) {
                CustomTimeEditorView(
                    times: $notificationService.notificationPreferences.customMindfulPauseTimes
                )
            }
        }
    }
}

struct NotificationToggleRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.vertical, 4)
    }
}

struct ScheduledNotificationRow: View {
    let notification: ScheduledNotification
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.subheadline)
                    .foregroundColor(AppColors.text)
                
                Text(notification.body)
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .lineLimit(2)
                
                if let scheduledDate = notification.scheduledDate {
                    Text(scheduledDate, style: .time)
                        .font(.caption2)
                        .foregroundColor(AppColors.primary)
                }
            }
            
            Spacer()
            
            Image(systemName: "clock.fill")
                .foregroundColor(AppColors.secondaryText)
                .font(.caption)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NotificationSettingsView()
}
