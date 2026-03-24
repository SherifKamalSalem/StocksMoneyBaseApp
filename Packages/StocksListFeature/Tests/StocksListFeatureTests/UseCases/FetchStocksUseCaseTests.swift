import Testing
@testable import StocksListFeature
import Core
import Networking

struct FetchStocksUseCaseTests {

    @Test
    func testFetchStocksSuccess() async throws {
        let repository = TestMockStocksRepository()
        repository.mockStocks = [Stock.mock(id: "AAPL"), Stock.mock(id: "GOOGL")]

        let useCase = FetchStocksUseCase(repository: repository)
        let stocks = try await useCase.execute()

        #expect(stocks.count == 2)
        #expect(stocks[0].id == "AAPL")
        #expect(stocks[1].id == "GOOGL")
    }

    @Test("propagates repository error")
    func testFetchStocksError() async {
        let repository = TestMockStocksRepository()
        repository.mockError = NetworkError.offline

        let useCase = FetchStocksUseCase(repository: repository)

        do {
            _ = try await useCase.execute()
            Issue.record("expected error")
        } catch {
            #expect(error is NetworkError)
        }
    }

    @Test
    func testFetchStocksEmpty() async throws {
        let repository = TestMockStocksRepository()
        repository.mockStocks = []

        let useCase = FetchStocksUseCase(repository: repository)
        let stocks = try await useCase.execute()

        #expect(stocks.isEmpty)
    }
}
