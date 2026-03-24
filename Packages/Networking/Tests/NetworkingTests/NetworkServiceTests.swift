import Foundation
import Testing
@testable import Networking

private enum URLProtocolStubStorage {
    static var response: HTTPURLResponse?
    static var data = Data()
    static var error: Error?

    static func reset() {
        response = nil
        data = Data()
        error = nil
    }
}

private final class URLProtocolStub: URLProtocol, @unchecked Sendable {

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        if let error = URLProtocolStubStorage.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }

        if let response = URLProtocolStubStorage.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }

        client?.urlProtocol(self, didLoad: URLProtocolStubStorage.data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private struct StubEndpoint: Endpoint {
    let baseURL: String = "https://example.com"
    let path: String = "/stocks"
    let method: HTTPMethod = .get
}

private struct EmptyResponse: Decodable, Sendable {}

struct NetworkServiceTests {

    private func makeService() -> NetworkService {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        let session = URLSession(configuration: configuration)
        return NetworkService(session: session)
    }

    private func makeResponse(statusCode: Int) -> HTTPURLResponse {
        HTTPURLResponse(
            url: URL(string: "https://example.com/stocks")!,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
        )!
    }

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

    @Test("Network service maps 401 to unauthorized")
    func testUnauthorizedStatusMapping() async {
        URLProtocolStubStorage.reset()
        URLProtocolStubStorage.response = makeResponse(statusCode: 401)
        URLProtocolStubStorage.data = Data("unauthorized".utf8)

        do {
            let _: EmptyResponse = try await makeService().request(StubEndpoint())
            Issue.record("expected unauthorized error")
        } catch let error as NetworkError {
            guard case .unauthorized = error else {
                Issue.record("expected unauthorized, got \(error)")
                return
            }
        } catch {
            Issue.record("unexpected error \(error)")
        }
    }

    @Test("Network service maps 429 to rate limited")
    func testRateLimitedStatusMapping() async {
        URLProtocolStubStorage.reset()
        URLProtocolStubStorage.response = makeResponse(statusCode: 429)
        URLProtocolStubStorage.data = Data("rate limited".utf8)

        do {
            let _: EmptyResponse = try await makeService().request(StubEndpoint())
            Issue.record("expected rate limited error")
        } catch let error as NetworkError {
            guard case .rateLimited = error else {
                Issue.record("expected rate limited, got \(error)")
                return
            }
        } catch {
            Issue.record("unexpected error \(error)")
        }
    }

    @Test("Network service maps timeout errors")
    func testTimeoutMapping() async {
        URLProtocolStubStorage.reset()
        URLProtocolStubStorage.error = URLError(.timedOut)

        do {
            let _: EmptyResponse = try await makeService().request(StubEndpoint())
            Issue.record("expected timeout error")
        } catch let error as NetworkError {
            guard case .timedOut = error else {
                Issue.record("expected timedOut, got \(error)")
                return
            }
        } catch {
            Issue.record("unexpected error \(error)")
        }
    }

    @Test("Network service treats empty bodies as no data")
    func testNoDataForEmptyBody() async {
        URLProtocolStubStorage.reset()
        URLProtocolStubStorage.response = makeResponse(statusCode: 200)
        URLProtocolStubStorage.data = Data()

        do {
            let _: EmptyResponse = try await makeService().request(StubEndpoint())
            Issue.record("expected no data error")
        } catch let error as NetworkError {
            guard case .noData = error else {
                Issue.record("expected noData, got \(error)")
                return
            }
        } catch {
            Issue.record("unexpected error \(error)")
        }
    }
}
