import SwiftUI

struct MostUsedAppsCard: View {
    let apps: [AppUsage]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(AppColors.primary)
                    .font(.title2)
                Text("En Çok Kullanılan Uygulamalar")
                    .font(.headline)
                Spacer()
            }
            
            VStack(spacing: 12) {
                ForEach(Array(apps.enumerated()), id: \.element.id) { index, app in
                    AppUsageRow(
                        app: app,
                        rank: index + 1,
                        isTopThree: index < 3
                    )
                }
            }
            
            HStack {
                Spacer()
                Text("📱 Uygulama kullanım sürelerinizi takip edin")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct AppUsageRow: View {
    let app: AppUsage
    let rank: Int
    let isTopThree: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank badge
            ZStack {
                Circle()
                    .fill(isTopThree ? AppColors.primary : AppColors.background)
                    .frame(width: 28, height: 28)
                
                Text("\(rank)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(isTopThree ? .white : AppColors.secondaryText)
            }
            
            // App icon placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(AppColors.primary.opacity(0.2))
                .frame(width: 32, height: 32)
                .overlay(
                    Text(String(app.appName.prefix(1)))
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(AppColors.primary)
                )
            
            // App name
            VStack(alignment: .leading, spacing: 2) {
                Text(app.appName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(AppColors.text)
                
                Text("\(app.sessions) oturum")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            Spacer()
            
            // Usage time
            VStack(alignment: .trailing, spacing: 2) {
                Text(app.formattedUsageTime)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                
                Text("\(Int(app.usageTime / 60)) dakika")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    MostUsedAppsCard(apps: [
        AppUsage(appName: "Instagram", usageTime: 7200, sessions: 15),
        AppUsage(appName: "TikTok", usageTime: 5400, sessions: 12),
        AppUsage(appName: "YouTube", usageTime: 3600, sessions: 8)
    ])
}
