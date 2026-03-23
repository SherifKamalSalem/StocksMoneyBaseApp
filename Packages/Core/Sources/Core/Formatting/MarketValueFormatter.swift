import Foundation

@MainActor
public enum MarketValueFormatter {

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let signedNumberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.positivePrefix = "+"
        return formatter
    }()

    private static let signedPercentFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.positivePrefix = "+"
        formatter.positiveSuffix = "%"
        formatter.negativeSuffix = "%"
        return formatter
    }()

    private static let abbreviatedFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    public static func currency(_ value: Double, currencyCode: String?) -> String {
        currencyFormatter.currencyCode = currencyCode ?? "USD"
        return currencyFormatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }

    public static func signedNumber(_ value: Double) -> String {
        signedNumberFormatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    public static func signedPercent(_ value: Double) -> String {
        signedPercentFormatter.string(from: NSNumber(value: value)) ?? "\(value)%"
    }

    public static func abbreviated(_ value: Double) -> String {
        let sign = value < 0 ? "-" : ""
        let absoluteValue = abs(value)
        let (scaledValue, suffix) = abbreviatedComponents(for: absoluteValue)
        let formattedNumber = abbreviatedFormatter.string(from: NSNumber(value: scaledValue)) ?? "\(scaledValue)"
        return sign + formattedNumber + suffix
    }

    private static func abbreviatedComponents(for value: Double) -> (Double, String) {
        switch value {
        case 1_000_000_000_000...:
            return (value / 1_000_000_000_000, "T")
        case 1_000_000_000...:
            return (value / 1_000_000_000, "B")
        case 1_000_000...:
            return (value / 1_000_000, "M")
        case 1_000...:
            return (value / 1_000, "K")
        default:
            return (value, "")
        }
    }
}
