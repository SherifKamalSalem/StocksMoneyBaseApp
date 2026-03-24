import Testing
@testable import StockDetailFeature
import Core

@MainActor
struct StockDetailViewModelTests {

    @Test("loads detail")
    func testLoadDetail() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(
            symbol: "AAPL",
            regularMarketPrice: 178.72,
            marketCap: 2_780_000_000_000
        )
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock(id: "AAPL", symbol: "AAPL")
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.stockDetail != nil)
        #expect(viewModel.stockDetail?.symbol == "AAPL")
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
    }

    @Test("handles error")
    func testLoadError() async {
        let repository = MockStockDetailRepository()
        repository.mockError = StocksError.networkUnavailable
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock()
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.stockDetail == nil)
        #expect(viewModel.showError == true)
        #expect(viewModel.error != nil)
    }

    @Test
    func testFormattedPrice() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(regularMarketPrice: 178.72)
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock(regularMarketPrice: 178.72, currency: "USD")
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.formattedPrice == "$178.72")
    }

    @Test("caps abbreviation")
    func testFormattedMarketCap() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(marketCap: 2_780_000_000_000)
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock()
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.formattedMarketCap == "2.78T")
    }

    @Test
    func testFormattedVolume() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(regularMarketVolume: 54_321_000)
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock()
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.formattedVolume == "54.32M")
    }

    @Test
    func testDismissError() async {
        let repository = MockStockDetailRepository()
        repository.mockError = StocksError.networkUnavailable
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock()
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.showError == true)

        viewModel.dismissError()

        #expect(viewModel.showError == false)
        #expect(viewModel.error == nil)
    }

    @Test
    func testFiftyTwoWeekRange() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(
            fiftyTwoWeekHigh: 199.62,
            fiftyTwoWeekLow: 124.17,
            currency: "USD"
        )
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock(currency: "USD")
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.fiftyTwoWeekRange == "$124.17 - $199.62")
    }

    @Test
    func testPositiveChange() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(regularMarketChangePercent: 1.5)
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock(regularMarketChangePercent: 1.5)
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.changeValue > 0)
        #expect(viewModel.formattedChangePercent.hasPrefix("+"))
    }

    @Test("display name priority")
    func testDisplayNameLong() async {
        let repository = MockStockDetailRepository()
        repository.mockStockDetail = StockDetail.mock(longName: "Apple Inc. (Full Name)")
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock()
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.displayName == "Apple Inc. (Full Name)")
    }

    @Test("falls back to list snapshot when detail data is unavailable")
    func testNoDataFallback() async {
        let repository = MockStockDetailRepository()
        repository.mockError = StocksError.dataNotFound
        let useCase = FetchStockDetailUseCase(repository: repository)
        let stock = Stock.mock(symbol: "AAPL", shortName: "Apple Inc.", regularMarketPrice: 178.72)
        let viewModel = StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)

        await viewModel.loadDetail()

        #expect(viewModel.stockDetail?.symbol == "AAPL")
        #expect(viewModel.showError == false)
        #expect(viewModel.error == nil)
    }
}
