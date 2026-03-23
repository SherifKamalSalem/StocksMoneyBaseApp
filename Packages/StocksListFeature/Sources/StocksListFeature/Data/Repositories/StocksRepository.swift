import Foundation
import Core
import Networking

/// Concrete repository for fetching stock list data from the network.
public struct StocksRepository: StocksRepositoryProtocol, Sendable {

    private let networkService: NetworkServiceProtocol

    public init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }

    public func fetchMarketSummary() async throws -> [Stock] {
        do {
            let response: MarketSummaryResponseDTO = try await networkService.request(
                StocksEndpoint.getMarketSummary()
            )
            return response.marketSummaryAndSparkResponse.result.map(StockMapper.map)
        } catch let error as NetworkError {
            throw error.asStocksError
        } catch {
            throw StocksError.unknown("Unable to load stocks right now. Please try again.")
        }
    }
}
