import Foundation
import Core

public protocol FetchStocksUseCaseProtocol: Sendable {
    func execute() async throws -> [Stock]
}

public struct FetchStocksUseCase: FetchStocksUseCaseProtocol, Sendable {

    private let repository: StocksRepositoryProtocol

    public init(repository: StocksRepositoryProtocol) {
        self.repository = repository
    }

    public func execute() async throws -> [Stock] {
        try await repository.fetchMarketSummary()
    }
}
