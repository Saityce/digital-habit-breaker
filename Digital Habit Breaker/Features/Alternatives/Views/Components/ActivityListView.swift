import SwiftUI

struct ActivityListView: View {
    @ObservedObject var viewModel: AlternativesViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Aktiviteler")
                    .font(.headline)
                    .foregroundColor(AppColors.text)
                
                Spacer()
                
                Text("\(viewModel.getActivities(for: viewModel.selectedCategory).count) aktivite")
                    .font(.caption)
                    .foregroundColor(AppColors.secondaryText)
            }
            
            if viewModel.getActivities(for: viewModel.selectedCategory).isEmpty {
                EmptyActivityView()
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.getActivities(for: viewModel.selectedCategory)) { activity in
                        ActivityCard(
                            activity: activity,
                            viewModel: viewModel
                        )
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct ActivityCard: View {
    let activity: AlternativeActivity
    @ObservedObject var viewModel: AlternativesViewModel
    @State private var showingDetails = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(activity.name)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.text)
                    
                    Text(activity.description)
                        .font(.caption)
                        .foregroundColor(AppColors.secondaryText)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Button(action: {
                    showingDetails = true
                }) {
                    Image(systemName: "info.circle")
                        .foregroundColor(AppColors.primary)
                        .font(.title3)
                }
            }
            
            // Tags and duration
            HStack {
                // Tags
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(activity.tags, id: \.self) { tag in
                            Text(tag)
                                .font(.caption2)
                                .foregroundColor(AppColors.primary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(AppColors.primary.opacity(0.1))
                                .cornerRadius(4)
                        }
                    }
                }
                
                Spacer()
                
                // Duration and difficulty
                VStack(alignment: .trailing, spacing: 4) {
                    Text(activity.formattedDuration)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(AppColors.text)
                    
                    Text(activity.difficulty.rawValue)
                        .font(.caption2)
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(activity.difficulty.color)
                        .cornerRadius(4)
                }
            }
            
            // Rating and completion
            HStack {
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(AppColors.warning)
                        .font(.caption)
                    
                    Text(String(format: "%.1f", activity.averageRating))
                        .font(.caption)
                        .foregroundColor(AppColors.text)
                    
                    Text("(\(activity.totalRatings))")
                        .font(.caption2)
                        .foregroundColor(AppColors.secondaryText)
                }
                
                Spacer()
                
                // Complete button
                Button(action: {
                    viewModel.selectedActivity = activity
                    // Show completion modal
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Tamamla")
                    }
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.success)
                    .cornerRadius(8)
                }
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

struct EmptyActivityView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "leaf")
                .foregroundColor(AppColors.secondaryText)
                .font(.title)
            
            Text("Bu kategoride aktivite bulunamadı")
                .font(.subheadline)
                .foregroundColor(AppColors.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

#Preview {
    ActivityListView(viewModel: AlternativesViewModel())
}
