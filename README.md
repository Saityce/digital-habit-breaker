<div align="center">

# Digital Habit Breaker

**An iOS digital wellbeing app that transforms unconscious screen habits into mindful pauses and healthier daily routines.**

[![Platform](https://img.shields.io/badge/Platform-iOS%2018.5%2B-0A84FF?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.0-F05138?style=for-the-badge&logo=swift&logoColor=white)](https://swift.org/)
[![UI](https://img.shields.io/badge/Framework-SwiftUI%20%2B%20Charts-4A90E2?style=for-the-badge)](https://developer.apple.com/xcode/swiftui/)
[![Architecture](https://img.shields.io/badge/Architecture-MVVM-7ED321?style=for-the-badge)](#architecture--project-structure)
[![Privacy](https://img.shields.io/badge/Privacy-On--Device%20First-2ECC71?style=for-the-badge)](#privacy--data-management)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)](LICENSE)

<br />

[Features](#-features) · [Tech Stack](#-tech-stack) · [Architecture](#-architecture--project-structure) · [Getting Started](#-getting-started) · [Developer Notes](#-developer-notes) · [Contributing](#-contributing)

</div>

---

## Overview

**Digital Habit Breaker** is a native **SwiftUI** digital wellbeing app for iOS designed around *mindful awareness* rather than rigid screen blocking alone.

By combining daily screen time tracking with guided breathing exercises, curated offline alternatives, mood/reflection journaling, and streak mechanics, it helps users interrupt automatic phone-checking loops and build healthier digital habits.

> [!NOTE]
> The in-app UI is currently localized in **Turkish** (`Bugün`, `İçgörüler`, `Duraklama`, `Alternatifler`, `İlerleme`) and runs out of the box on the **iOS Simulator** via the built-in `MockDataService` without requiring special Screen Time entitlements.

---

## Features

The application is structured around 5 core tabs and a background service layer:

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>☀️ Today (<code>Bugün</code>)</h3>
      <ul>
        <li>Time-of-day dynamic greeting and daily digital wellness tips</li>
        <li>Daily screen time summary and goal progress tracking</li>
        <li>Most-used apps breakdown by session count and duration</li>
        <li>Quick-launch <strong>Mindful Pause</strong> trigger card</li>
        <li><code>FamilyControls</code> authorization status and permission card</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>📊 Insights (<code>İçgörüler</code>)</h3>
      <ul>
        <li>Interactive usage charts powered by <code>Swift Charts</code></li>
        <li>Switchable timeframes (daily, weekly, etc.)</li>
        <li>Peak usage hours analysis</li>
        <li>Habit pattern detection and productivity metrics</li>
      </ul>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>⏸️ Mindful Pause (<code>Duraklama</code>)</h3>
      <ul>
        <li>Customizable <strong>Breathing Exercise</strong> (inhale / hold / exhale durations and cycle count)</li>
        <li>Guided session timer with haptic feedback</li>
        <li>Session analytics and completion celebration view</li>
        <li>Direct transition into offline alternative activities</li>
      </ul>
    </td>
    <td width="50%" valign="top">
      <h3>🌿 Alternatives (<code>Alternatifler</code>)</h3>
      <ul>
        <li>Curated offline activity database across 8 categories (Quick, Longer, Morning, Evening, Physical, Mindfulness, Social, Creative)</li>
        <li>Daily Challenge card to encourage habit replacement</li>
        <li>Activity rating, notes, and completion analytics</li>
      </ul>
    </td>
  </tr>
</table>

### 📈 Progress & Personal Growth (`İlerleme`)
- **Progress Rings:** Visual rings tracking screen time, mindful pauses, and alternative activities.
- **Goals & Streaks:** Custom goal creation alongside current and longest streak tracking.
- **Achievements & Mood:** Unlockable badges, weekly mood check-ins, and guided weekly reflection prompts.

### 🔔 Smart Notifications & Background Tasks
- Configurable daily check-ins for morning intentions, midday check-ins, and evening reviews (`NotificationSettingsView`).
- Periodic background monitoring, data sync, and reminder scheduling via `BGAppRefreshTask` (`BackgroundTaskService`).

---

## Tech Stack

| Layer | Technologies |
| :--- | :--- |
| **UI & Visualization** | `SwiftUI`, `Charts` (Swift Charts) |
| **Screen Time & Controls** | `FamilyControls`, `DeviceActivity`, `ManagedSettings` |
| **Persistence & Sync** | `CoreData` (programmatic `NSManagedObjectModel`), `NSPersistentCloudKitContainer` |
| **Reactive & Async** | `Combine`, Swift Concurrency (`async/await`, `@MainActor`) |
| **Notifications & Background** | `UserNotifications`, `BackgroundTasks` |
| **Deployment Target** | iOS 18.5+ · Swift 5 |

---

## Architecture & Project Structure

The codebase follows a **feature-based modular MVVM** architecture:

```text
Digital Habit Breaker/
├── Digital_Habit_BreakerApp.swift        # App entry point & Core Data context injection
├── ContentView.swift                     # Root 5-tab TabView navigation
├── Core/
│   ├── Constants/                        # Color palette (AppColors) & UI/goal constants (AppConstants)
│   ├── Data/                             # Programmatic Core Data schema (CoreDataModelBuilder)
│   └── Extensions/                       # SwiftUI View extensions
├── Features/
│   ├── Today/                            # Daily dashboard, ViewModel, and summary cards
│   ├── Insights/                         # Usage charts, peak hours, and habit patterns
│   ├── Pause/                            # Guided breathing timer, pattern settings, and celebration flow
│   ├── Alternatives/                     # Categorized offline activity database and daily challenges
│   ├── Progress/                         # Progress rings, goals, streaks, achievements, and mood/reflection
│   └── Settings/                         # Notification permissions and schedule preferences
└── Services/
    ├── DataManager.swift                 # Core Data + CloudKit container management
    ├── ScreenTimeService.swift           # FamilyControls / DeviceActivity integration (+ Simulator mock)
    ├── NotificationService.swift         # Local notification authorization and scheduling
    ├── BackgroundTaskService.swift       # BGTaskScheduler registration and periodic refresh handlers
    ├── PrivacyService.swift              # Consent, data retention (7–365 days), export & deletion controls
    └── MockDataService.swift             # Sample data generator for Simulator development
```

---

## Getting Started

### Prerequisites
- **macOS** with **Xcode 16+** (iOS 18.5 SDK)
- An **Apple Developer** account if testing `FamilyControls` / CloudKit on a physical device *(not required for Simulator)*

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Saityce/digital-habit-breaker.git
   cd digital-habit-breaker
   ```

2. **Open in Xcode:**
   ```bash
   open "Digital Habit Breaker.xcodeproj"
   ```

3. **Configure Signing & Identifiers (if needed):**
   - Select the **Digital Habit Breaker** target → **Signing & Capabilities**.
   - Choose your own **Team** and a unique **Bundle Identifier**.
   - If enabling CloudKit, App Groups, or Background Tasks on a device, update the container/task identifiers to match your bundle ID in:
     - `Services/DataManager.swift` (`iCloud.*` and `group.*` identifiers)
     - `Services/BackgroundTaskService.swift` (`BGTaskScheduler` task identifiers)

4. **Build and Run:**
   - Select an **iOS Simulator** (e.g., iPhone 16) and press `Cmd + R`.

---

## Privacy & Data Management

- **On-Device First:** User goals, mindful pause logs, and activity history are stored locally in Core Data.
- **Transparent Controls:** `PrivacyService` provides consent state, configurable retention periods (7–365 days), and data export/deletion hooks.
- **Simulator-Safe Testing:** `#if targetEnvironment(simulator)` guards allow full UI and flow testing without live Screen Time permissions.

---

## Developer Notes

This project is under active development. For full Screen Time reporting and CloudKit / App Group syncing on physical devices:
- Request and enable the **Family Controls** capability in the Apple Developer Portal.
- Add the corresponding App Group, iCloud, and Family Controls keys to `Digital_Habit_Breaker.entitlements`.
- Connect a `DeviceActivityReport` extension inside `ScreenTimeService.loadRealScreenTimeData()`.

---

## Contributing

Contributions are welcome!

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/your-feature`)
3. Commit your changes (`git commit -m "feat: describe your change"`)
4. Push to the branch (`git push origin feature/your-feature`)
5. Open a **Pull Request**

---

## License

This project is licensed under the [MIT License](LICENSE).

---

<div align="center">

Built for a more intentional relationship with screens.

</div>
