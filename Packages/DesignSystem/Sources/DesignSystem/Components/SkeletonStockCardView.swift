import SwiftUI

public struct SkeletonStockCardView: View {

    public init() {}

    public var body: some View {
        HStack(spacing: AppSpacing.md) {
            // Symbol placeholder
            RoundedRectangle(cornerRadius: AppCornerRadius.small)
                .fill(AppColors.divider)
                .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                // Name placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppColors.divider)
                    .frame(width: 120, height: 16)

                // Symbol placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppColors.divider)
                    .frame(width: 60, height: 12)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: AppSpacing.xs) {
                // Price placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppColors.divider)
                    .frame(width: 70, height: 16)

                // Change placeholder
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppColors.divider)
                    .frame(width: 50, height: 12)
            }
        }
        .padding(AppSpacing.md)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
        .shadow(color: AppColors.shadow, radius: 4, x: 0, y: 2)
        .shimmer()
    }
}

#Preview {
    SkeletonStockCardView()
        .padding()
        .background(AppColors.background)
}
