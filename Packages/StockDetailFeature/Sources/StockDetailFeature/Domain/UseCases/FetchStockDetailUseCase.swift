import Foundation
import Core
import Networking

public protocol FetchStockDetailUseCaseProtocol: Sendable {
    func execute(symbol: String) async throws -> StockDetail
}

public protocol StockDetailRepositoryProtocol: Sendable {
    func fetchStockDetail(symbol: String) async throws -> StockDetail
}

public struct FetchStockDetailUseCase: FetchStockDetailUseCaseProtocol, Sendable {

    private let repository: StockDetailRepositoryProtocol

    public init(repository: StockDetailRepositoryProtocol) {
        self.repository = repository
    }

    public func execute(symbol: String) async throws -> StockDetail {
        try await repository.fetchStockDetail(symbol: symbol)
    }
}
