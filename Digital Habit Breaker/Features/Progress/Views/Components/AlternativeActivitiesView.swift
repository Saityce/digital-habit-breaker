import SwiftUI

struct AlternativeActivitiesView: View {
    @ObservedObject var viewModel: AlternativesViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "leaf.fill")
                            .foregroundColor(AppColors.success)
                            .font(.system(size: 50))
                        
                        Text("Alternatif Aktiviteler")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(AppColors.text)
                        
                        Text("Ekran sürenizi azaltmak için önerilen aktiviteler")
                            .font(.subheadline)
                            .foregroundColor(AppColors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                    
                    // Quick activities
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Hızlı Aktiviteler (2-5 dk)")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.getActivities(for: .quick)) { activity in
                                AlternativeActivityRow(activity: activity, viewModel: viewModel)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                    
                    // Longer activities
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Uzun Aktiviteler (15-30 dk)")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.getActivities(for: .longer)) { activity in
                                AlternativeActivityRow(activity: activity, viewModel: viewModel)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                    
                    // Random suggestion
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Bugünün Önerisi")
                            .font(.headline)
                            .foregroundColor(AppColors.text)
                        
                        if let randomActivity = viewModel.getRandomActivity() {
                            RandomActivityCard(activity: randomActivity, viewModel: viewModel)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                }
                .padding()
            }
            .background(AppColors.background)
            .navigationTitle("Alternatif Aktiviteler")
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

struct AlternativeActivityRow: View {
    let activity: AlternativeActivity
    @ObservedObject var viewModel: AlternativesViewModel
    @State private var showingDetails = false
    
    var body: some View {
        HStack {
            Image(systemName: activity.category.icon)
                .foregroundColor(activity.category.color)
                .font(.title3)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                
                Text(activity.description)
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(activity.formattedDuration)
                    .font(.caption)
                    .foregroundColor(AppColors.primary)
                
                Text(activity.difficulty.rawValue)
                    .font(.caption2)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(activity.difficulty.color)
                    .cornerRadius(4)
            }
            
            Button(action: {
                showingDetails = true
            }) {
                Image(systemName: "chevron.right")
                    .foregroundColor(AppColors.secondaryText)
                    .font(.caption)
            }
        }
        .padding()
        .background(AppColors.background)
        .cornerRadius(8)
        .sheet(isPresented: $showingDetails) {
            ActivityDetailView(activity: activity, viewModel: viewModel)
        }
    }
}

struct RandomActivityCard: View {
    let activity: AlternativeActivity
    @ObservedObject var viewModel: AlternativesViewModel
    @State private var showingDetails = false
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: activity.category.icon)
                .foregroundColor(activity.category.color)
                .font(.system(size: 40))
            
            VStack(spacing: 8) {
                Text(activity.name)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(AppColors.text)
                    .multilineTextAlignment(.center)
                
                Text(activity.description)
                    .font(.subheadline)
                    .foregroundColor(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                
                HStack {
                    Text(activity.formattedDuration)
                        .font(.caption)
                        .foregroundColor(AppColors.primary)
                    
                    Text("•")
                        .foregroundColor(AppColors.secondaryText)
                    
                    Text(activity.difficulty.rawValue)
                        .font(.caption)
                        .foregroundColor(AppColors.text)
                }
            }
            
            Button(action: {
                showingDetails = true
            }) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Başla")
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(AppColors.primary)
                .cornerRadius(8)
            }
        }
        .padding()
        .background(AppColors.background)
        .cornerRadius(12)
        .sheet(isPresented: $showingDetails) {
            ActivityDetailView(activity: activity, viewModel: viewModel)
        }
    }
}

#Preview {
    AlternativeActivitiesView(viewModel: AlternativesViewModel())
}
