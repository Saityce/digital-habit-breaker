<div align="center">

# Digital Habit Breaker

**Bilinçsiz ekran alışkanlıklarını farkındalığa ve sağlıklı rutinlere dönüştüren iOS uygulaması.**

[![Platform](https://img.shields.io/badge/Platform-iOS%2018.5%2B-0A84FF?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0-F05138?style=for-the-badge&logo=swift&logoColor=white)](https://swift.org/)
[![UI](https://img.shields.io/badge/Framework-SwiftUI%20%2B%20Charts-4A90E2?style=for-the-badge)](https://developer.apple.com/xcode/swiftui/)
[![Architecture](https://img.shields.io/badge/Architecture-MVVM-7ED321?style=for-the-badge)](#mimari-ve-klasör-yapısı)
[![Privacy](https://img.shields.io/badge/Privacy-On--Device%20First-2ECC71?style=for-the-badge)](#gizlilik-ve-veri-yönetimi)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

<br />

[Özellikler](#-özellikler) · [Teknoloji Yığını](#-teknoloji-yığını) · [Mimari](#-mimari-ve-klasör-yapısı) · [Kurulum](#-kurulum) · [Geliştirici Notları](#-geliştirici-notları) · [Katkıda Bulunma](#-katkıda-bulunma)

</div>

---

## Proje Hakkında

**Digital Habit Breaker**, telefon kullanımını yalnızca kısıtlamak yerine *farkındalık* kazandırmayı hedefleyen, **SwiftUI** ile geliştirilmiş yerel (native) bir iOS dijital iyi oluş (digital wellbeing) uygulamasıdır.

Günlük ekran süresi takibini; rehberli nefes egzersizleri, ekran dışı alternatif aktivite önerileri, ruh hali/yansıma günlüğü ve seri (streak) mekanikleriyle birleştirerek otomatikleşmiş dijital alışkanlık döngülerini kırmaya yardımcı olur.

> [!NOTE]
> Uygulama arayüzü tamamen **Türkçe** olarak tasarlanmıştır ve **iOS Simülatör** üzerinde dahili `MockDataService` desteği sayesinde ekstra Apple Developer yetkisi gerekmeden doğrudan test edilebilir.

---

## Özellikler

Uygulama 5 ana sekme ve arka plan servis katmanı etrafında şekillenmiştir:

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>☀️ Bugün (Today)</h3>
      <ul>
        <li>Günün saatine göre dinamik karşılama ve günlük dijital sağlık ipuçları</li>
        <li>Günlük ekran süresi özeti ve hedef ilerleme takibi</li>
        <li>En çok kullanılan uygulamalar listesi (oturum sayısı ve süre bazlı)</li>
        <li>Hızlı <strong>Mindful Duraklama</strong> tetikleyicisi</li>
        <li><code>FamilyControls</code> yetkilendirme durumu ve izin kartı</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>📊 İçgörüler (Insights)</h3>
      <ul>
        <li><code>Swift Charts</code> ile görselleştirilmiş kullanım grafikleri</li>
        <li>Günlük / haftalık vb. zaman aralığı seçimi</li>
        <li>En yoğun kullanım saatleri (Peak Usage) analizi</li>
        <li>Alışkanlık örüntüleri (Habit Patterns) ve verimlilik metrikleri</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>⏸️ Mindful Duraklama (Pause)</h3>
      <ul>
        <li>Özelleştirilebilir <strong>Nefes Egzersizi</strong> (nefes al / tut / ver süreleri ve döngü sayısı)</li>
        <li>Haptic geri bildirimli rehberli oturum zamanlayıcısı</li>
        <li>Oturum istatistikleri ve tamamlama kutlama ekranı</li>
        <li>Duraklama sonrası doğrudan alternatif aktivitelere geçiş</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>🌿 Alternatifler (Alternatives)</h3>
      <ul>
        <li>8 farklı kategoride (Hızlı, Uzun, Sabah, Akşam, Fiziksel, Farkındalık, Sosyal, Yaratıcı) küratörlü aktivite veritabanı</li>
        <li>Günlük Meydan Okuma (Daily Challenge) kartı</li>
        <li>Tamamlanan aktiviteler için puanlama, not alma ve analiz özeti</li>
      </ul>
    </td>
  </tr>
</table>

### 📈 İlerleme ve Kişisel Gelişim (`Progress`)
- **İlerleme Halkaları:** Ekran süresi, mindful duraklama ve alternatif aktivite hedefleri için görsel halkalar.
- **Hedef ve Seri Takibi:** Özel hedefler oluşturma, mevcut ve en uzun seri (streak) takibi.
- **Başarımlar & Ruh Hali:** Kilit açılabilir rozetler, haftalık ruh hali (mood) kaydı ve haftalık yansıma (reflection) soruları.

### 🔔 Akıllı Bildirimler ve Arka Plan Görevleri
- Sabah hedefi, öğle kontrolü ve akşam değerlendirmesi için zamanlanmış bildirim tercihleri (`NotificationSettingsView`).
- `BGAppRefreshTask` tabanlı periyodik ekran süresi kontrolü, veri senkronizasyonu ve hatırlatıcı akışı (`BackgroundTaskService`).

---

## Teknoloji Yığını

| Katman | Kullanılan Teknoloji |
| :--- | :--- |
| **Arayüz** | `SwiftUI`, `Charts` (Swift Charts) |
| **Ekran Süresi & Kısıtlama** | `FamilyControls`, `DeviceActivity`, `ManagedSettings` |
| **Veri Kalıcılığı & Senkronizasyon** | `CoreData` (kod tabanlı `NSManagedObjectModel`), `NSPersistentCloudKitContainer` |
| **Reaktif Akış** | `Combine`, Swift Concurrency (`async/await`, `@MainActor`) |
| **Bildirim & Arka Plan** | `UserNotifications`, `BackgroundTasks` |
| **Minimum Hedef** | iOS 18.5+ · Swift 5 |

---

## Mimari ve Klasör Yapısı

Proje, özellik odaklı (**Feature-based**) modüler **MVVM** mimarisiyle düzenlenmiştir:

```text
Digital Habit Breaker/
├── Digital_Habit_BreakerApp.swift        # Uygulama giriş noktası & Core Data context enjeksiyonu
├── ContentView.swift                     # 5 sekmeli ana TabView yapısı
├── Core/
│   ├── Constants/                        # Renk paleti (AppColors) ve sabitler (AppConstants)
│   ├── Data/                             # Programatik Core Data şeması (CoreDataModelBuilder)
│   └── Extensions/                       # SwiftUI View yardımcıları
├── Features/
│   ├── Today/                            # Günlük özet ekranı, ViewModel ve kart bileşenleri
│   ├── Insights/                         # Grafikler, yoğun saatler ve örüntü analizi
│   ├── Pause/                            # Nefes egzersizi, ayarlar ve kutlama akışı
│   ├── Alternatives/                     # Kategori bazlı offline aktivite veritabanı ve günlük görevler
│   ├── Progress/                         # Halkalar, hedefler, seriler, başarımlar ve ruh hali
│   └── Settings/                         # Bildirim izinleri ve tercih ekranı
└── Services/
    ├── DataManager.swift                 # Core Data + CloudKit container yönetimi
    ├── ScreenTimeService.swift           # FamilyControls / DeviceActivity entegrasyonu (+ Simulator mock)
    ├── NotificationService.swift         # Yerel bildirim planlama ve yetkilendirme
    ├── BackgroundTaskService.swift       # BGTaskScheduler kayıt ve periyodik görev yönetimi
    ├── PrivacyService.swift              # Rıza, veri saklama süresi ve veri silme/dışa aktarma ayarları
    └── MockDataService.swift             # Simülatör geliştirme ortamı için örnek veri üreticisi
```

---

## Kurulum

### Gereksinimler
- **macOS** ve **Xcode 16+** (iOS 18.5 SDK)
- Gerçek cihazda `FamilyControls` / CloudKit özelliklerini denemek için **Apple Developer** hesabı (Simülatör için gerekli değildir)

### Adımlar

1. **Depoyu klonlayın:**
   ```bash
   git clone https://github.com/Saityce/digital-habit-breaker.git
   cd digital-habit-breaker
   ```

2. **Xcode ile açın:**
   ```bash
   open "Digital Habit Breaker.xcodeproj"
   ```

3. **Signing & Identifier ayarlarını güncelleyin (gerekirse):**
   - Xcode'da proje hedefini (**Digital Habit Breaker**) seçin → **Signing & Capabilities**.
   - Kendi **Team** ve benzersiz **Bundle Identifier** değerinizi seçin.
   - CloudKit / App Groups / Background Tasks kullanacaksanız aşağıdaki dosyalardaki tanımlayıcıları kendi bundle ID'nize göre güncelleyin:
     - `Services/DataManager.swift` (`iCloud.*` ve `group.*` container tanımları)
     - `Services/BackgroundTaskService.swift` (`BGTaskScheduler` görev kimlikleri)

4. **Çalıştırın:**
   - Bir **iOS Simulator** (ör. iPhone 16) seçip `Cmd + R` ile başlatın.

---

## Gizlilik ve Veri Yönetimi

- **Cihaz İçi Öncelik:** Kullanıcı hedefleri, duraklama kayıtları ve aktivite verileri cihaz içi Core Data veritabanında saklanır.
- **Şeffaf Kontroller:** `PrivacyService` üzerinden açık rıza, veri saklama süresi (7–365 gün) ve veri temizleme/dışa aktarma altyapısı tanımlıdır.
- **Simülatör Desteği:** `#if targetEnvironment(simulator)` derleme koşulları sayesinde gerçek ekran süresi verisi olmadan güvenli test yapılabilir.

---

## Geliştirici Notları

Bu proje aktif gelişim sürecindedir. Gerçek cihazda tam Screen Time raporlaması ve App Group / CloudKit senkronizasyonu için:
- Apple Developer Portal üzerinden **Family Controls** entitlement onayının alınması,
- `Digital_Habit_Breaker.entitlements` dosyasına ilgili App Group / iCloud / Family Controls yetkilerinin eklenmesi,
- `ScreenTimeService.loadRealScreenTimeData()` içinde `DeviceActivityReport` uzantısı ile gerçek cihaz verisinin bağlanması önerilir.

---

## Katkıda Bulunma

Katkılarınız memnuniyetle karşılanır!

1. Projeyi fork'layın
2. Yeni bir özellik dalı oluşturun (`git checkout -b feature/yeni-ozellik`)
3. Değişikliklerinizi commit edin (`git commit -m "feat: yeni özellik açıklaması"`)
4. Dalınızı push edin (`git push origin feature/yeni-ozellik`)
5. Bir **Pull Request** açın

---

## Lisans

Bu proje [MIT Lisansı](LICENSE) ile lisanslanmıştır.

---

<div align="center">

Ekranla daha bilinçli bir ilişki için geliştirildi.

</div>
