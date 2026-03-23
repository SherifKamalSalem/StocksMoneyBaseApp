import Foundation
import Core

public final class MockStocksRepository: StocksRepositoryProtocol, @unchecked Sendable {

    public var mockStocks: [Stock] = Stock.mockList
    public var mockError: Error?
    public var fetchMarketSummaryCallCount = 0

    public init() {}

    public func fetchMarketSummary() async throws -> [Stock] {
        fetchMarketSummaryCallCount += 1
        if let error = mockError {
            throw error
        }
        return mockStocks
    }
}
