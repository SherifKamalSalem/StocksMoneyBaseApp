import Foundation

public enum StocksError: LocalizedError, Sendable {
    case networkUnavailable
    case requestTimedOut
    case unauthorized
    case rateLimited
    case dataNotFound
    case invalidResponse
    case serverUnavailable
    case unknown(String)

    public var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "Network unavailable"
        case .requestTimedOut:
            return "Request timed out"
        case .unauthorized:
            return "Authentication failed"
        case .rateLimited:
            return "Rate limit exceeded"
        case .dataNotFound:
            return "No data found"
        case .invalidResponse:
            return "Invalid server response"
        case .serverUnavailable:
            return "Server unavailable"
        case .unknown(let message):
            return message
        }
    }

    public var userMessage: String {
        switch self {
        case .networkUnavailable:
            return "Please check your internet connection and try again."
        case .requestTimedOut:
            return "The request timed out. Please try again."
        case .unauthorized:
            return "Authentication failed. Please verify your API key configuration."
        case .rateLimited:
            return "Rate limit exceeded. Please wait a moment and try again."
        case .dataNotFound:
            return "No data found. Please try again."
        case .invalidResponse:
            return "We couldn't process the server response. Please try again."
        case .serverUnavailable:
            return "Server error. Please try again later."
        case .unknown(let msg):
            return msg
        }
    }
}
