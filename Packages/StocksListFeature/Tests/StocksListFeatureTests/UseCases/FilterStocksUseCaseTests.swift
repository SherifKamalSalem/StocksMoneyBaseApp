import Testing
@testable import StocksListFeature
import Core

struct FilterStocksUseCaseTests {

    let useCase = FilterStocksUseCase()
    let stocks = Stock.mockList

    @Test
    func testEmptyQuery() {
        let result = useCase.execute(stocks: stocks, query: "")
        #expect(result.count == stocks.count)
    }

    @Test
    func testFilterBySymbol() {
        let result = useCase.execute(stocks: stocks, query: "AAPL")
        #expect(result.count == 1)
        #expect(result.first?.symbol == "AAPL")
    }

    @Test("matches by name")
    func testFilterByName() {
        let result = useCase.execute(stocks: stocks, query: "Apple")
        #expect(result.count == 1)
        #expect(result.first?.shortName == "Apple Inc.")
    }

    @Test("case insensitive")
    func testCaseInsensitive() {
        let result = useCase.execute(stocks: stocks, query: "aapl")
        #expect(result.count == 1)
        #expect(result.first?.symbol == "AAPL")
    }

    @Test("no match returns empty")
    func testNoMatch() {
        let result = useCase.execute(stocks: stocks, query: "ZZZZ")
        #expect(result.isEmpty)
    }

    @Test
    func testPartialMatch() {
        let result = useCase.execute(stocks: stocks, query: "Inc")
        #expect(result.count >= 2)
    }
}
