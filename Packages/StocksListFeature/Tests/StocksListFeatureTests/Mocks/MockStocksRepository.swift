import Foundation
import Core
@testable import StocksListFeature

final class TestMockStocksRepository: StocksRepositoryProtocol, @unchecked Sendable {

    var mockStocks: [Stock] = Stock.mockList
    var mockError: Error?
    var fetchMarketSummaryCallCount = 0

    func fetchMarketSummary() async throws -> [Stock] {
        fetchMarketSummaryCallCount += 1
        if let error = mockError {
            throw error
        }
        return mockStocks
    }
}
