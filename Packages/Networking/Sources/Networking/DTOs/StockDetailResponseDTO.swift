import Foundation

public struct StockDetailResponseDTO: Decodable {
    public let price: StockPriceDTO?
    public let summaryDetail: SummaryDetailDTO?
    public let quoteType: QuoteTypeDTO?
}

public struct StockPriceDTO: Decodable {
    public let symbol: String?
    public let shortName: String?
    public let longName: String?
    public let regularMarketPrice: QuoteValueDTO?
    public let regularMarketChange: QuoteValueDTO?
    public let regularMarketChangePercent: QuoteValueDTO?
    public let regularMarketVolume: QuoteValueDTO?
    public let marketCap: QuoteValueDTO?
    public let currency: String?
    public let exchange: String?
}

public struct SummaryDetailDTO: Decodable {
    public let fiftyTwoWeekHigh: QuoteValueDTO?
    public let fiftyTwoWeekLow: QuoteValueDTO?
    public let marketCap: QuoteValueDTO?
    public let volume: QuoteValueDTO?
}

public struct QuoteTypeDTO: Decodable {
    public let symbol: String?
    public let shortName: String?
    public let longName: String?
    public let exchange: String?
}
