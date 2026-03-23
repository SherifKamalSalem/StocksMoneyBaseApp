import Foundation
import Core
import Networking
import StocksListFeature
import StockDetailFeature

struct StockDetailRepositoryImpl: StockDetailRepositoryProtocol {

    let networkService: NetworkServiceProtocol

    func fetchStockDetail(symbol: String) async throws -> StockDetail {
        let response: StockDetailResponseDTO = try await networkService.request(
            StocksEndpoint.getStockDetail(symbol: symbol)
        )
        return StockMapper.mapDetail(response)
    }
}
