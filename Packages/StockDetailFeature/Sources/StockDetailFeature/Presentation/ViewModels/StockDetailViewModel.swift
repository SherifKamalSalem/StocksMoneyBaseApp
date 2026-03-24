import Foundation
import Core

@Observable
@MainActor
public final class StockDetailViewModel {

    public private(set) var stock: Stock
    public private(set) var stockDetail: StockDetail?
    public private(set) var isLoading = false
    public private(set) var error: Error?
    public var showError = false

    public var formattedPrice: String {
        let price = stockDetail?.regularMarketPrice ?? stock.regularMarketPrice
        return formatCurrency(price)
    }
    public var formattedChange: String {
        let change = stockDetail?.regularMarketChange ?? stock.regularMarketChange
        return Self.changeFormatter.string(from: NSNumber(value: change)) ?? "\(change)"
    }
    public var formattedChangePercent: String {
        let percent = stockDetail?.regularMarketChangePercent ?? stock.regularMarketChangePercent
        return Self.percentFormatter.string(from: NSNumber(value: percent)) ?? "\(percent)%"
    }
    public var changeValue: Double {
        stockDetail?.regularMarketChangePercent ?? stock.regularMarketChangePercent
    }
    public var formattedMarketCap: String {
        guard let cap = stockDetail?.marketCap else { return "N/A" }
        // rough abbreviation
        return formatLargeNumber(cap)
    }
    public var formattedVolume: String {
        guard let volume = stockDetail?.regularMarketVolume else { return "N/A" }
        return formatLargeNumber(Double(volume))
    }
    public var fiftyTwoWeekRange: String {
        guard let low = stockDetail?.fiftyTwoWeekLow,
              let high = stockDetail?.fiftyTwoWeekHigh else { return "N/A" }
        return "\(formatCurrency(low)) - \(formatCurrency(high))"
    }
    public var formattedFiftyTwoWeekHigh: String {
        guard let high = stockDetail?.fiftyTwoWeekHigh else { return "N/A" }
        return formatCurrency(high)
    }
    public var formattedFiftyTwoWeekLow: String {
        guard let low = stockDetail?.fiftyTwoWeekLow else { return "N/A" }
        return formatCurrency(low)
    }
    public var displayName: String {
        stockDetail?.longName ?? stockDetail?.shortName ?? stock.shortName
    }
    public var exchange: String {
        stockDetail?.exchange ?? "N/A"
    }

    private let fetchStockDetailUseCase: FetchStockDetailUseCaseProtocol

    public init(
        stock: Stock,
        fetchStockDetailUseCase: FetchStockDetailUseCaseProtocol
    ) {
        self.stock = stock
        self.fetchStockDetailUseCase = fetchStockDetailUseCase
    }

    public func loadDetail() async {
        isLoading = true

        do {
            stockDetail = try await fetchStockDetailUseCase.execute(symbol: stock.symbol)
            error = nil
            showError = false
        } catch {
            self.error = error
            self.showError = true
        }

        isLoading = false
    }

    public func dismissError() {
        showError = false
        error = nil
    }

    // MARK: - Formatters

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let changeFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.positivePrefix = "+"
        return formatter
    }()

    private static let percentFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.positivePrefix = "+"
        formatter.positiveSuffix = "%"
        formatter.negativeSuffix = "%"
        return formatter
    }()

    private func formatCurrency(_ value: Double) -> String {
        let formatter = Self.currencyFormatter
        formatter.currencyCode = stock.currency ?? "USD"
        return formatter.string(from: NSNumber(value: value)) ?? "$\(value)"
    }

    private func formatLargeNumber(_ value: Double) -> String {
        let trillion = 1_000_000_000_000.0
        let billion = 1_000_000_000.0
        let million = 1_000_000.0
        let thousand = 1_000.0

        if value >= trillion {
            return String(format: "%.2fT", value / trillion)
        } else if value >= billion {
            return String(format: "%.2fB", value / billion)
        } else if value >= million {
            return String(format: "%.2fM", value / million)
        } else if value >= thousand {
            return String(format: "%.2fK", value / thousand)
        }
        return String(format: "%.0f", value)
    }
}
