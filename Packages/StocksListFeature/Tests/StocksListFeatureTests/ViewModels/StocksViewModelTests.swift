import Testing
@testable import StocksListFeature
import Core

@MainActor
struct StocksViewModelTests {

    @Test("loads stocks")
    func testLoadStocks() async {
        let repository = TestMockStocksRepository()
        repository.mockStocks = [Stock.mock(id: "AAPL"), Stock.mock(id: "GOOGL")]
        let useCase = FetchStocksUseCase(repository: repository)
        let viewModel = StocksViewModel(fetchStocksUseCase: useCase)

        await viewModel.loadStocks()

        #expect(viewModel.stocks.count == 2)
        #expect(viewModel.filteredStocks.count == 2)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
        #expect(viewModel.showError == false)
    }

    @Test("handles error state")
    func testErrorState() async {
        let repository = TestMockStocksRepository()
        repository.mockError = StocksError.networkUnavailable
        let useCase = FetchStocksUseCase(repository: repository)
        let viewModel = StocksViewModel(fetchStocksUseCase: useCase)

        await viewModel.loadStocks()

        #expect(viewModel.stocks.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.showError == true)
        #expect(viewModel.error != nil)
    }

    @Test("filters stocks by query")
    func testFilterStocks() async {
        let repository = TestMockStocksRepository()
        repository.mockStocks = [
            Stock.mock(id: "AAPL", symbol: "AAPL", shortName: "Apple Inc."),
            Stock.mock(id: "GOOGL", symbol: "GOOGL", shortName: "Alphabet Inc."),
            Stock.mock(id: "MSFT", symbol: "MSFT", shortName: "Microsoft Corporation")
        ]
        let useCase = FetchStocksUseCase(repository: repository)
        let viewModel = StocksViewModel(fetchStocksUseCase: useCase)

        await viewModel.loadStocks()
        viewModel.searchQuery = "Apple"

        #expect(viewModel.filteredStocks.count == 1)
        #expect(viewModel.filteredStocks.first?.symbol == "AAPL")
    }

    @Test
    func testDismissError() async {
        let repository = TestMockStocksRepository()
        repository.mockError = StocksError.networkUnavailable
        let useCase = FetchStocksUseCase(repository: repository)
        let viewModel = StocksViewModel(fetchStocksUseCase: useCase)

        await viewModel.loadStocks()

        #expect(viewModel.showError == true)
        #expect(viewModel.error != nil)

        viewModel.dismissError()

        #expect(viewModel.showError == false)
        #expect(viewModel.error == nil)
    }

    @Test("empty search returns all")
    func testEmptySearchReturnsAll() async {
        let repository = TestMockStocksRepository()
        repository.mockStocks = Stock.mockList
        let useCase = FetchStocksUseCase(repository: repository)
        let viewModel = StocksViewModel(fetchStocksUseCase: useCase)

        await viewModel.loadStocks()
        viewModel.searchQuery = "AAPL"

        #expect(viewModel.filteredStocks.count == 1)

        viewModel.searchQuery = ""

        #expect(viewModel.filteredStocks.count == viewModel.stocks.count)
    }

    @Test("auto refresh reloads and stops")
    func testAutoRefresh() async {
        let repository = TestMockStocksRepository()
        let useCase = FetchStocksUseCase(repository: repository)
        let viewModel = StocksViewModel(
            fetchStocksUseCase: useCase,
            refreshInterval: .milliseconds(10)
        )

        viewModel.startAutoRefresh()
        try? await Task.sleep(for: .milliseconds(35))
        viewModel.stopAutoRefresh()

        let callCountAfterStop = repository.fetchMarketSummaryCallCount

        #expect(callCountAfterStop >= 2)

        try? await Task.sleep(for: .milliseconds(20))

        #expect(repository.fetchMarketSummaryCallCount == callCountAfterStop)
    }
}
