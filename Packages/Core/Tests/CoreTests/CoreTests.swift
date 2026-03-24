//
//  CoreTests.swift
//  Core
//

import Testing
@testable import Core

struct CoreTests {

    @Test("Stock mock creates valid instance")
    func testStockMock() {
        let stock = Stock.mock()
        #expect(stock.symbol == "AAPL")
        #expect(stock.shortName == "Apple Inc.")
        #expect(stock.regularMarketPrice == 178.72)
    }

    @Test("StockDetail mock creates valid instance")
    func testStockDetailMock() {
        let detail = StockDetail.mock()
        #expect(detail.symbol == "AAPL")
        #expect(detail.marketCap == 2_780_000_000_000)
    }

    @Test("Collection safe subscript returns element for valid index")
    func testSafeSubscriptValid() {
        let array = [1, 2, 3]
        #expect(array[safe: 0] == 1)
        #expect(array[safe: 2] == 3)
    }

    @Test("Collection safe subscript returns nil for invalid index")
    func testSafeSubscriptInvalid() {
        let array = [1, 2, 3]
        #expect(array[safe: 5] == nil)
        #expect(array[safe: -1] == nil)
    }
}
