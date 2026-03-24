//
//  NetworkServiceTests.swift
//  Networking
//

import Testing
@testable import Networking

struct NetworkServiceTests {

    @Test("StocksEndpoint should have correct base URL")
    func testBaseURL() {
        let endpoint = StocksEndpoint.getMarketSummary()
        #expect(endpoint.baseURL == "https://apidojo-yahoo-finance-v1.p.rapidapi.com")
    }

    @Test("Market summary endpoint has correct path")
    func testMarketSummaryPath() {
        let endpoint = StocksEndpoint.getMarketSummary()
        #expect(endpoint.path == "/market/v2/get-summary")
    }

    @Test("Stock detail endpoint has correct path")
    func testStockDetailPath() {
        let endpoint = StocksEndpoint.getStockDetail(symbol: "AAPL")
        #expect(endpoint.path == "/stock/v2/get-summary")
    }

    @Test("Market summary endpoint has region query parameter")
    func testMarketSummaryQueryParams() {
        let endpoint = StocksEndpoint.getMarketSummary(region: "US")
        #expect(endpoint.queryParameters["region"] == "US")
    }

    @Test("Stock detail endpoint has symbol and region query parameters")
    func testStockDetailQueryParams() {
        let endpoint = StocksEndpoint.getStockDetail(symbol: "AAPL", region: "US")
        #expect(endpoint.queryParameters["symbol"] == "AAPL")
        #expect(endpoint.queryParameters["region"] == "US")
    }

    @Test("Endpoints include RapidAPI headers")
    func testHeaders() {
        let endpoint = StocksEndpoint.getMarketSummary()
        #expect(endpoint.headers["X-RapidAPI-Host"] == "apidojo-yahoo-finance-v1.p.rapidapi.com")
        #expect(endpoint.headers["X-RapidAPI-Key"] != nil)
    }

    @Test("All endpoints use GET method")
    func testHTTPMethod() {
        let summary = StocksEndpoint.getMarketSummary()
        let detail = StocksEndpoint.getStockDetail(symbol: "AAPL")
        #expect(summary.method == .get)
        #expect(detail.method == .get)
    }

    @Test("Mock service returns configured response")
    func testMockService() async throws {
        let mockService = MockNetworkService()
        let mockDTO = MarketSummaryResponseDTO(
            marketSummaryAndSparkResponse: MarketSummaryAndSparkResponseDTO(
                result: [
                    MarketResultDTO(
                        symbol: "AAPL",
                        shortName: "Apple Inc.",
                        regularMarketPrice: QuoteValueDTO(raw: 178.72, fmt: "178.72"),
                        regularMarketChange: QuoteValueDTO(raw: 2.35, fmt: "2.35"),
                        regularMarketChangePercent: QuoteValueDTO(raw: 1.33, fmt: "1.33%"),
                        currency: "USD"
                    )
                ]
            )
        )
        mockService.mockResponse = mockDTO

        let response: MarketSummaryResponseDTO = try await mockService.request(StocksEndpoint.getMarketSummary())

        #expect(response.marketSummaryAndSparkResponse.result.count == 1)
        #expect(response.marketSummaryAndSparkResponse.result.first?.symbol == "AAPL")
    }

    @Test("Mock service can throw error")
    func testMockServiceError() async {
        let mockService = MockNetworkService()
        mockService.mockError = NetworkError.offline

        do {
            let _: MarketSummaryResponseDTO = try await mockService.request(StocksEndpoint.getMarketSummary())
            #expect(Bool(false), "Should have thrown")
        } catch {
            #expect(error is NetworkError)
        }
    }

    @Test("Mock service tracks call count")
    func testMockServiceCallCount() async throws {
        let mockService = MockNetworkService()
        mockService.mockError = NetworkError.noData

        #expect(mockService.requestCallCount == 0)

        _ = try? await mockService.request(StocksEndpoint.getMarketSummary()) as MarketSummaryResponseDTO

        #expect(mockService.requestCallCount == 1)
    }
}
