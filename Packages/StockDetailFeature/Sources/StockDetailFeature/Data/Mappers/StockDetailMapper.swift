import Foundation
import Core
import Networking

/// Maps StockDetailResponseDTO to the domain StockDetail model.
public enum StockDetailMapper {

    public static func map(_ dto: StockDetailResponseDTO) -> StockDetail {
        let price = dto.price
        let summary = dto.summaryDetail
        let quoteType = dto.quoteType

        return StockDetail(
            id: price?.symbol ?? quoteType?.symbol ?? "",
            symbol: price?.symbol ?? quoteType?.symbol ?? "",
            shortName: price?.shortName ?? quoteType?.shortName ?? "",
            longName: price?.longName ?? quoteType?.longName,
            regularMarketPrice: price?.regularMarketPrice?.raw ?? 0.0,
            regularMarketChange: price?.regularMarketChange?.raw ?? 0.0,
            regularMarketChangePercent: price?.regularMarketChangePercent?.raw ?? 0.0,
            regularMarketVolume: price?.regularMarketVolume?.raw.flatMap { Int($0) },
            marketCap: price?.marketCap?.raw ?? summary?.marketCap?.raw,
            fiftyTwoWeekHigh: summary?.fiftyTwoWeekHigh?.raw,
            fiftyTwoWeekLow: summary?.fiftyTwoWeekLow?.raw,
            currency: price?.currency,
            exchange: price?.exchange ?? quoteType?.exchange
        )
    }
}
