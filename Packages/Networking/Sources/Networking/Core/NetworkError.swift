import Foundation

public enum NetworkError: Error, LocalizedError, Sendable {
    case invalidURL
    case noData
    case decodingFailed(String)
    case serverError(statusCode: Int)
    case invalidResponse
    case offline
    case timedOut
    case notFound
    case unauthorized
    case rateLimited
    case unknown(String)

    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .noData:
            return "No data was returned by the server."
        case .decodingFailed(let detail):
            return "Failed to process server response. (\(detail))"
        case .serverError(let statusCode):
            return "Server error (HTTP \(statusCode))."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .offline:
            return "No internet connection."
        case .timedOut:
            return "The request timed out."
        case .notFound:
            return "The requested resource was not found."
        case .unauthorized:
            return "Authentication failed. Please check your API key."
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again."
        case .unknown(let message):
            return "An unexpected error occurred: \(message)"
        }
    }

    public var userMessage: String {
        switch self {
        case .offline:
            return "Please check your internet connection and try again."
        case .timedOut:
            return "The request timed out. Please try again."
        case .notFound:
            return "No results found. Try a different search."
        case .serverError:
            return "Server error. Please try again later."
        case .unauthorized:
            return "Authentication failed. Please verify your API key configuration."
        case .rateLimited:
            return "Rate limit exceeded. Data will refresh shortly."
        case .decodingFailed:
            return "We couldn't process the server response. Please try again."
        default:
            return "Something went wrong. Please try again."
        }
    }
}
