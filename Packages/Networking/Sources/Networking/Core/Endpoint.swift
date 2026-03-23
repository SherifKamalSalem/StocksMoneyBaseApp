import Foundation

public protocol Endpoint: Sendable {
    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String] { get }
    var queryParameters: [String: String] { get }
    var body: Data? { get }
}

public extension Endpoint {
    var headers: [String: String] {
        ["Accept": "application/json"]
    }

    var queryParameters: [String: String] {
        [:]
    }

    var body: Data? {
        nil
    }
}
