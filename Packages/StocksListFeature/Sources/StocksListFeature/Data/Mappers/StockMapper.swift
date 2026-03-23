import Foundation
import Core
import Networking

/// Maps MarketResultDTO to the domain Stock model.
public enum StockMapper {

    public static func map(_ dto: MarketResultDTO) -> Stock {
        Stock(
            id: dto.symbol,
            symbol: dto.symbol,
            shortName: dto.shortName ?? dto.symbol,
            regularMarketPrice: dto.regularMarketPrice?.raw ?? 0.0,
            regularMarketChange: dto.regularMarketChange?.raw ?? 0.0,
            regularMarketChangePercent: dto.regularMarketChangePercent?.raw ?? 0.0,
            currency: dto.currency
        )
    }
}
