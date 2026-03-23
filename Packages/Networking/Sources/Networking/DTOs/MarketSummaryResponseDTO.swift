import Foundation

public struct MarketSummaryResponseDTO: Decodable {
    public let marketSummaryAndSparkResponse: MarketSummaryAndSparkResponseDTO
}

public struct MarketSummaryAndSparkResponseDTO: Decodable {
    public let result: [MarketResultDTO]
}

public struct MarketResultDTO: Decodable {
    public let symbol: String
    public let shortName: String?
    public let regularMarketPrice: QuoteValueDTO?
    public let regularMarketChange: QuoteValueDTO?
    public let regularMarketChangePercent: QuoteValueDTO?
    public let currency: String?
}

public struct QuoteValueDTO: Decodable {
    public let raw: Double?
    public let fmt: String?
}
