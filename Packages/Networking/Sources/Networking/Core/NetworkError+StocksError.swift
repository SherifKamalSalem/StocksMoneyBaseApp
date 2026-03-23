import Core

public extension NetworkError {
    var asStocksError: StocksError {
        switch self {
        case .offline:
            return .networkUnavailable
        case .timedOut:
            return .requestTimedOut
        case .unauthorized:
            return .unauthorized
        case .rateLimited:
            return .rateLimited
        case .notFound, .noData:
            return .dataNotFound
        case .serverError:
            return .serverUnavailable
        case .invalidResponse, .decodingFailed:
            return .invalidResponse
        case .invalidURL:
            return .unknown("The request configuration is invalid.")
        case .unknown(let message):
            return .unknown(message)
        }
    }
}
