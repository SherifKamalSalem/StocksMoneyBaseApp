import Foundation
import Core

/// Repository protocol for fetching stock list data.
public protocol StocksRepositoryProtocol: Sendable {
    func fetchMarketSummary() async throws -> [Stock]
}
