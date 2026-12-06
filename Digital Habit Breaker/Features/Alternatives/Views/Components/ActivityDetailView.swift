import SwiftUI

struct ActivityDetailView: View {
    let activity: AlternativeActivity
    @ObservedObject var viewModel: AlternativesViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var rating = 0
    @State private var notes = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: activity.category.icon)
                                .foregroundColor(activity.category.color)
                                .font(.largeTitle)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(activity.name)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(AppColors.text)
                                
                                Text(activity.category.displayName)
                                    .font(.subheadline)
                                    .foregroundColor(activity.category.color)
                            }
                            
                            Spacer()
                        }
                        
                        Text(activity.description)
                            .font(.body)
                            .foregroundColor(AppColors.text)
                            .multilineTextAlignment(.leading)
                    }
                    
                    // Stats
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Detaylar")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        HStack {
                            StatCard(
                                title: "Süre",
                                value: activity.formattedDuration,
                                icon: "clock.fill",
                                color: AppColors.primary
                            )
                            
                            StatCard(
                                title: "Zorluk",
                                value: activity.difficulty.rawValue,
                                icon: "exclamationmark.triangle.fill",
                                color: activity.difficulty.color
                            )
                            
                            StatCard(
                                title: "Puan",
                                value: String(format: "%.1f", activity.averageRating),
                                icon: "star.fill",
                                color: AppColors.warning
                            )
                        }
                    }
                    
                    // Tags
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Etiketler")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 80))
                        ], spacing: 8) {
                            ForEach(activity.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.caption)
                                    .foregroundColor(AppColors.primary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(AppColors.primary.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Rating
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Puanınız")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        HStack {
                            ForEach(1...5, id: \.self) { star in
                                Button(action: {
                                    rating = star
                                }) {
                                    Image(systemName: star <= rating ? "star.fill" : "star")
                                        .foregroundColor(star <= rating ? AppColors.warning : AppColors.secondaryText)
                                        .font(.title2)
                                }
                            }
                        }
                    }
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Notlar (İsteğe bağlı)")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        TextField("Aktivite hakkında notlarınız...", text: $notes, axis: .vertical)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .lineLimit(3...6)
                    }
                    
                    // Complete button
                    Button(action: {
                        viewModel.completeActivity(activity, rating: rating, notes: notes)
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Aktiviteyi Tamamla")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.success)
                        .cornerRadius(12)
                    }
                    .disabled(rating == 0)
                    .opacity(rating == 0 ? 0.6 : 1.0)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Aktivite Detayı")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct StatCard: View {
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
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(AppColors.text)
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    ActivityDetailView(
        activity: AlternativeActivity(
            id: "test",
            name: "Test Aktivite",
            description: "Test açıklaması",
            category: .quick,
            estimatedDuration: 300,
            difficulty: .easy,
            tags: ["test", "demo"],
            averageRating: 4.5,
            totalRatings: 10
        ),
        viewModel: AlternativesViewModel()
    )
}
