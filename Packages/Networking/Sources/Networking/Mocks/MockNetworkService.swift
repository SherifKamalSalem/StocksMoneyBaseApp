import Foundation

public final class MockNetworkService: NetworkServiceProtocol, @unchecked Sendable {

    public var mockResponse: Any?
    public var mockError: Error?
    public var delay: TimeInterval = 0
    public var requestCallCount = 0

    public init() {}

    public func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        requestCallCount += 1

        if delay > 0 {
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }

        if let error = mockError {
            throw error
        }

        guard let response = mockResponse as? T else {
            throw NetworkError.noData
        }

        return response
    }
}
