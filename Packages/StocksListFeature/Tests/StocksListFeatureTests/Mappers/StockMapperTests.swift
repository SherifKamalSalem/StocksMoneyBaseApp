import Foundation
import Testing
@testable import StocksListFeature
import Networking

struct StockMapperTests {

    @Test("falls back to symbol when short name is missing")
    func testSymbolFallback() throws {
        let data = Data(
            #"""
            {
              "symbol": "AAPL",
              "shortName": null,
              "regularMarketPrice": { "raw": 178.72, "fmt": "178.72" },
              "regularMarketChange": { "raw": 2.35, "fmt": "2.35" },
              "regularMarketChangePercent": { "raw": 1.33, "fmt": "1.33%" },
              "currency": "USD"
            }
            """#.utf8
        )

        let dto = try JSONDecoder().decode(MarketResultDTO.self, from: data)
        let stock = StockMapper.map(dto)

        #expect(stock.shortName == "AAPL")
        #expect(stock.currency == "USD")
    }
}
