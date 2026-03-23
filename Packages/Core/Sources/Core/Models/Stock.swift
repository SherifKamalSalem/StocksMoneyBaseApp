import Foundation

public struct Stock: Identifiable, Hashable, Sendable, Equatable {
    public let id: String
    public let symbol: String
    public let shortName: String
    public let regularMarketPrice: Double
    public let regularMarketChange: Double
    public let regularMarketChangePercent: Double
    public let currency: String?

    public init(
        id: String,
        symbol: String,
        shortName: String,
        regularMarketPrice: Double,
        regularMarketChange: Double,
        regularMarketChangePercent: Double,
        currency: String? = nil
    ) {
        self.id = id
        self.symbol = symbol
        self.shortName = shortName
        self.regularMarketPrice = regularMarketPrice
        self.regularMarketChange = regularMarketChange
        self.regularMarketChangePercent = regularMarketChangePercent
        self.currency = currency
    }
}

public extension Stock {
    static func mock(
        id: String = "AAPL",
        symbol: String = "AAPL",
        shortName: String = "Apple Inc.",
        regularMarketPrice: Double = 178.72,
        regularMarketChange: Double = 2.35,
        regularMarketChangePercent: Double = 1.33,
        currency: String? = "USD"
    ) -> Stock {
        Stock(
            id: id,
            symbol: symbol,
            shortName: shortName,
            regularMarketPrice: regularMarketPrice,
            regularMarketChange: regularMarketChange,
            regularMarketChangePercent: regularMarketChangePercent,
            currency: currency
        )
    }

    static let mockList: [Stock] = [
        .mock(),
        .mock(id: "GOOGL", symbol: "GOOGL", shortName: "Alphabet Inc.", regularMarketPrice: 141.80, regularMarketChange: -0.55, regularMarketChangePercent: -0.39),
        .mock(id: "MSFT", symbol: "MSFT", shortName: "Microsoft Corporation", regularMarketPrice: 378.91, regularMarketChange: 4.12, regularMarketChangePercent: 1.10),
        .mock(id: "AMZN", symbol: "AMZN", shortName: "Amazon.com Inc.", regularMarketPrice: 178.25),
        .mock(id: "TSLA", symbol: "TSLA", shortName: "Tesla Inc.", regularMarketPrice: 248.48, regularMarketChange: -3.22, regularMarketChangePercent: -1.28)
    ]
}
