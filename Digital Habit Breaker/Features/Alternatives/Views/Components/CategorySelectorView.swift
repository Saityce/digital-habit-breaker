import SwiftUI

struct CategorySelectorView: View {
    @ObservedObject var viewModel: AlternativesViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Kategori Seçin")
                .font(.headline)
                .foregroundColor(AppColors.text)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(ActivityCategory.allCases, id: \.self) { category in
                    CategoryButton(
                        category: category,
                        isSelected: viewModel.selectedCategory == category,
                        action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                viewModel.selectedCategory = category
                            }
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

struct CategoryButton: View {
    let category: ActivityCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: category.icon)
                    .foregroundColor(isSelected ? .white : category.color)
                    .font(.title2)
                
                VStack(spacing: 4) {
                    Text(category.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(isSelected ? .white : AppColors.text)
                        .multilineTextAlignment(.center)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? category.color : category.color.opacity(0.1)
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

#Preview {
    CategorySelectorView(viewModel: AlternativesViewModel())
}
