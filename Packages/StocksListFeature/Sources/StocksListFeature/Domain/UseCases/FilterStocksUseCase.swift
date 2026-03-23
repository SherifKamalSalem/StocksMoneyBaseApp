import Foundation
import Core

public struct FilterStocksUseCase: Sendable {

    public init() {}

    public func execute(stocks: [Stock], query: String) -> [Stock] {
        guard !query.isEmpty else { return stocks }
        let q = query.lowercased()
        return stocks.filter {
            $0.symbol.lowercased().contains(q) || $0.shortName.lowercased().contains(q)
        }
    }
}
