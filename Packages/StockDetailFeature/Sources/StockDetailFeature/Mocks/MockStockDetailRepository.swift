import Foundation
import Core

public final class MockStockDetailRepository: StockDetailRepositoryProtocol, @unchecked Sendable {

    public var mockStockDetail: StockDetail = StockDetail.mock()
    public var mockError: Error?
    public var fetchCallCount = 0

    public init() {}

    public func fetchStockDetail(symbol: String) async throws -> StockDetail {
        fetchCallCount += 1
        if let error = mockError {
            throw error
        }
        return mockStockDetail
    }
}
