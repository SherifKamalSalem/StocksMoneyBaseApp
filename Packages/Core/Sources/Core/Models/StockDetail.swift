import Foundation

public struct StockDetail: Identifiable, Sendable, Equatable {
    public let id: String
    public let symbol: String
    public let shortName: String
    public let longName: String?
    public let regularMarketPrice: Double
    public let regularMarketChange: Double
    public let regularMarketChangePercent: Double
    public let regularMarketVolume: Int?
    public let marketCap: Double?
    public let fiftyTwoWeekHigh: Double?
    public let fiftyTwoWeekLow: Double?
    public let currency: String?
    public let exchange: String?

    public init(
        id: String,
        symbol: String,
        shortName: String,
        longName: String? = nil,
        regularMarketPrice: Double,
        regularMarketChange: Double,
        regularMarketChangePercent: Double,
        regularMarketVolume: Int? = nil,
        marketCap: Double? = nil,
        fiftyTwoWeekHigh: Double? = nil,
        fiftyTwoWeekLow: Double? = nil,
        currency: String? = nil,
        exchange: String? = nil
    ) {
        self.id = id
        self.symbol = symbol
        self.shortName = shortName
        self.longName = longName
        self.regularMarketPrice = regularMarketPrice
        self.regularMarketChange = regularMarketChange
        self.regularMarketChangePercent = regularMarketChangePercent
        self.regularMarketVolume = regularMarketVolume
        self.marketCap = marketCap
        self.fiftyTwoWeekHigh = fiftyTwoWeekHigh
        self.fiftyTwoWeekLow = fiftyTwoWeekLow
        self.currency = currency
        self.exchange = exchange
    }
}

public extension StockDetail {
    static func mock(
        symbol: String = "AAPL",
        shortName: String = "Apple Inc.",
        longName: String? = "Apple Inc.",
        regularMarketPrice: Double = 178.72,
        regularMarketChange: Double = 2.35,
        regularMarketChangePercent: Double = 1.33,
        regularMarketVolume: Int? = 50_000_000,
        marketCap: Double? = 2_800_000_000_000,
        fiftyTwoWeekHigh: Double? = 199.62,
        fiftyTwoWeekLow: Double? = 124.17,
        currency: String? = "USD",
        exchange: String? = "NASDAQ"
    ) -> StockDetail {
        StockDetail(
            id: symbol,
            symbol: symbol,
            shortName: shortName,
            longName: longName,
            regularMarketPrice: regularMarketPrice,
            regularMarketChange: regularMarketChange,
            regularMarketChangePercent: regularMarketChangePercent,
            regularMarketVolume: regularMarketVolume,
            marketCap: marketCap,
            fiftyTwoWeekHigh: fiftyTwoWeekHigh,
            fiftyTwoWeekLow: fiftyTwoWeekLow,
            currency: currency,
            exchange: exchange
        )
    }
}
