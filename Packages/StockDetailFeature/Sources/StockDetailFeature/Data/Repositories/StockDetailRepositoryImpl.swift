import Foundation
import Core
import Networking

/// Concrete implementation of StockDetailRepositoryProtocol using network service.
public struct StockDetailRepositoryImpl: StockDetailRepositoryProtocol, Sendable {

    private let networkService: NetworkServiceProtocol

    public init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }

    public func fetchStockDetail(symbol: String) async throws -> StockDetail {
        let response: StockDetailResponseDTO = try await networkService.request(
            StocksEndpoint.getStockDetail(symbol: symbol)
        )
        return StockDetailMapper.map(response)
    }
}
