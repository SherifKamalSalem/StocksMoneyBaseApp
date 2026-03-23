import Foundation

public enum StocksError: LocalizedError, Sendable {
    case networkUnavailable
    case dataNotFound
    case unknown(String)

    public var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "Network unavailable"
        case .dataNotFound, .unknown:
            return nil
        }
    }

    public var userMessage: String {
        switch self {
        case .networkUnavailable:
            return "Please check your internet connection and try again."
        case .dataNotFound:
            return "No data found. Please try again."
        case .unknown(let msg):
            return msg
        }
    }
}
