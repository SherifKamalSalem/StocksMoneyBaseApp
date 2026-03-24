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

    public var errorMessage: String {
        if let stocksError = error as? StocksError {
            return stocksError.userMessage
        }
        return error?.localizedDescription ?? "Something went wrong. Please try again."
    }

    public var formattedPrice: String {
        let price = stockDetail?.regularMarketPrice ?? stock.regularMarketPrice
        return MarketValueFormatter.currency(price, currencyCode: displayCurrencyCode)
    }
    public var formattedChange: String {
        let change = stockDetail?.regularMarketChange ?? stock.regularMarketChange
        return MarketValueFormatter.signedNumber(change)
    }
    public var formattedChangePercent: String {
        let percent = stockDetail?.regularMarketChangePercent ?? stock.regularMarketChangePercent
        return MarketValueFormatter.signedPercent(percent)
    }
    public var changeValue: Double {
        stockDetail?.regularMarketChangePercent ?? stock.regularMarketChangePercent
    }
    public var formattedMarketCap: String {
        guard let cap = stockDetail?.marketCap else { return "N/A" }
        return MarketValueFormatter.abbreviated(cap)
    }
    public var formattedVolume: String {
        guard let volume = stockDetail?.regularMarketVolume else { return "N/A" }
        return MarketValueFormatter.abbreviated(Double(volume))
    }
    public var fiftyTwoWeekRange: String {
        guard let low = stockDetail?.fiftyTwoWeekLow,
              let high = stockDetail?.fiftyTwoWeekHigh else { return "N/A" }
        return "\(MarketValueFormatter.currency(low, currencyCode: displayCurrencyCode)) - \(MarketValueFormatter.currency(high, currencyCode: displayCurrencyCode))"
    }
    public var formattedFiftyTwoWeekHigh: String {
        guard let high = stockDetail?.fiftyTwoWeekHigh else { return "N/A" }
        return MarketValueFormatter.currency(high, currencyCode: displayCurrencyCode)
    }
    public var formattedFiftyTwoWeekLow: String {
        guard let low = stockDetail?.fiftyTwoWeekLow else { return "N/A" }
        return MarketValueFormatter.currency(low, currencyCode: displayCurrencyCode)
    }
    public var displayName: String {
        stockDetail?.longName ?? stockDetail?.shortName ?? stock.shortName
    }
    public var exchange: String {
        stockDetail?.exchange ?? "N/A"
    }

    private var displayCurrencyCode: String? {
        stockDetail?.currency ?? stock.currency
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
        } catch let stocksError as StocksError {
            switch stocksError {
            case .dataNotFound:
                stockDetail = StockDetail(
                    id: stock.symbol,
                    symbol: stock.symbol,
                    shortName: stock.shortName,
                    longName: nil,
                    regularMarketPrice: stock.regularMarketPrice,
                    regularMarketChange: stock.regularMarketChange,
                    regularMarketChangePercent: stock.regularMarketChangePercent,
                    regularMarketVolume: nil,
                    marketCap: nil,
                    fiftyTwoWeekHigh: nil,
                    fiftyTwoWeekLow: nil,
                    currency: stock.currency,
                    exchange: nil
                )
                self.error = nil
                self.showError = false
            default:
                self.error = stocksError
                self.showError = true
            }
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
}
