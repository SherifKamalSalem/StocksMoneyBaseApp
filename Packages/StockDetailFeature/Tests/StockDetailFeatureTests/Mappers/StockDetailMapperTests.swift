import Foundation
import Testing
@testable import StockDetailFeature
import Networking

struct StockDetailMapperTests {

    @Test("maps summary and price fields into the domain model")
    func testMapResponse() throws {
        let data = Data(
            #"""
            {
              "price": {
                "symbol": "AAPL",
                "shortName": "Apple Inc.",
                "longName": "Apple Incorporated",
                "regularMarketPrice": { "raw": 178.72, "fmt": "178.72" },
                "regularMarketChange": { "raw": 2.35, "fmt": "2.35" },
                "regularMarketChangePercent": { "raw": 1.33, "fmt": "1.33%" },
                "regularMarketVolume": { "raw": 54321000, "fmt": "54.321M" },
                "currency": "USD",
                "exchange": "NASDAQ"
              },
              "summaryDetail": {
                "marketCap": { "raw": 2780000000000, "fmt": "2.78T" },
                "fiftyTwoWeekHigh": { "raw": 199.62, "fmt": "199.62" },
                "fiftyTwoWeekLow": { "raw": 124.17, "fmt": "124.17" }
              },
              "quoteType": {
                "symbol": "AAPL",
                "shortName": "Apple Inc.",
                "longName": "Apple Incorporated",
                "exchange": "NASDAQ"
              }
            }
            """#.utf8
        )

        let dto = try JSONDecoder().decode(StockDetailResponseDTO.self, from: data)
        let detail = StockDetailMapper.map(dto)

        #expect(detail.symbol == "AAPL")
        #expect(detail.longName == "Apple Incorporated")
        #expect(detail.marketCap == 2_780_000_000_000)
        #expect(detail.regularMarketVolume == 54_321_000)
    }
}
