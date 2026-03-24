//
//  MockFetchStockDetailUseCase.swift
//  StockDetailFeatureTests
//

import Foundation
import Core
@testable import StockDetailFeature

final class MockFetchStockDetailUseCase: FetchStockDetailUseCaseProtocol, @unchecked Sendable {

    var mockStockDetail: StockDetail = StockDetail.mock()
    var mockError: Error?
    var executeCallCount = 0

    func execute(symbol: String) async throws -> StockDetail {
        executeCallCount += 1
        if let error = mockError {
            throw error
        }
        return mockStockDetail
    }
}
