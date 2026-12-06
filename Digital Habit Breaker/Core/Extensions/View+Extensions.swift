import SwiftUI

extension View {
    func standardCardStyle() -> some View {
        self
            .padding()
            .background(Color.white)
            .cornerRadius(AppConstants.standardCornerRadius)
            .shadow(
                color: .black.opacity(AppConstants.standardShadowOpacity),
                radius: AppConstants.standardShadowRadius,
                x: 0,
                y: 2
            )
    }
    
    func primaryButtonStyle() -> some View {
        self
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppColors.primary)
            .cornerRadius(AppConstants.smallCornerRadius)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .foregroundColor(AppColors.primary)
            .padding()
            .frame(maxWidth: .infinity)
            .background(AppColors.primary.opacity(0.1))
            .cornerRadius(AppConstants.smallCornerRadius)
    }
}
