import Foundation
import Core

public enum AppRoute: Hashable, Sendable {
    case stocksList
    case stockDetail(Stock)

    public var title: String {
        switch self {
        case .stocksList:
            return "Stocks"
        case .stockDetail(let stock):
            return stock.shortName
        }
    }
}
