import SwiftUI

public struct StockCardView: View {
    let symbol: String
    let name: String
    let price: String
    let change: String
    let changePercent: String
    let changeValue: Double
    let onTap: () -> Void

    public init(
        symbol: String,
        name: String,
        price: String,
        change: String,
        changePercent: String,
        changeValue: Double,
        onTap: @escaping () -> Void
    ) {
        self.symbol = symbol
        self.name = name
        self.price = price
        self.change = change
        self.changePercent = changePercent
        self.changeValue = changeValue
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: AppSpacing.md) {
                // Symbol badge
                Text(symbol.prefix(4))
                    .font(AppTypography.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(AppColors.primary)
                    .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.small))

                // Name and symbol
                VStack(alignment: .leading, spacing: AppSpacing.xxs) {
                    Text(name)
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.textPrimary)
                        .lineLimit(1)

                    Text(symbol)
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }

                Spacer()

                // Price and change
                VStack(alignment: .trailing, spacing: AppSpacing.xxs) {
                    Text(price)
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.textPrimary)

                    HStack(spacing: AppSpacing.xxs) {
                        Image(systemName: changeIcon)
                            .font(.system(size: 10, weight: .bold))

                        Text(changePercent)
                            .font(AppTypography.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(changeColor)
                    .padding(.horizontal, AppSpacing.xs)
                    .padding(.vertical, AppSpacing.xxs)
                    .background(
                        Capsule()
                            .fill(changeColor.opacity(0.12))
                    )
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(AppSpacing.md)
            .background(AppColors.backgroundCard)
            .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))
            .shadow(color: AppColors.shadow, radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name), \(symbol)")
        .accessibilityValue("Price \(price), change \(changePercent)")
        .accessibilityHint("Double tap to view stock details")
    }

    private var changeColor: Color {
        AppColors.changeColor(for: changeValue)
    }

    private var changeIcon: String {
        if changeValue > 0 { return "arrow.up.right" }
        if changeValue < 0 { return "arrow.down.right" }
        return "minus"
    }
}

#Preview {
    VStack(spacing: 12) {
        StockCardView(
            symbol: "AAPL",
            name: "Apple Inc.",
            price: "$178.72",
            change: "+2.35",
            changePercent: "+1.33%",
            changeValue: 1.33,
            onTap: {}
        )

        StockCardView(
            symbol: "GOOGL",
            name: "Alphabet Inc.",
            price: "$141.80",
            change: "-0.55",
            changePercent: "-0.39%",
            changeValue: -0.39,
            onTap: {}
        )
    }
    .padding()
    .background(AppColors.background)
}
