import Foundation

public protocol NetworkServiceProtocol: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T
}

public final class NetworkService: NetworkServiceProtocol, @unchecked Sendable {

    private let session: URLSession
    private let decoder: JSONDecoder

    public init(
        session: URLSession = .shared,
        decoder: JSONDecoder = {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .useDefaultKeys
            return decoder
        }()
    ) {
        self.session = session
        self.decoder = decoder
    }

    public func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> T {
        let request = try buildRequest(from: endpoint)
        #if DEBUG
        debugPrint("requesting: \(request.url ?? URL(fileURLWithPath: ""))")
        #endif

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotConnectToHost, .cannotFindHost, .dnsLookupFailed:
                throw NetworkError.offline
            case .timedOut:
                throw NetworkError.timedOut
            default:
                throw NetworkError.unknown(urlError.localizedDescription)
            }
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        if !(200...299).contains(httpResponse.statusCode) {
            switch httpResponse.statusCode {
            case 401:
                throw NetworkError.unauthorized
            case 404:
                throw NetworkError.notFound
            case 429:
                throw NetworkError.rateLimited
            case 400...599:
                throw NetworkError.serverError(statusCode: httpResponse.statusCode)
            default:
                throw NetworkError.invalidResponse
            }
        }

        // Some RapidAPI endpoints may respond with `204 No Content` (empty/whitespace body)
        if httpResponse.statusCode == 204 || data.isEmpty {
            throw NetworkError.noData
        }

        if let bodyString = String(data: data, encoding: .utf8),
           bodyString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw NetworkError.noData
        }

        do {
            let decoded = try decoder.decode(T.self, from: data)
            return decoded
        } catch let decodingError {
            #if DEBUG
            debugPrint("Decoding error: \(decodingError)")
            debugPrint("HTTP status: \(httpResponse.statusCode)")
            debugPrint("Response bytes: \(data.count)")
            if let jsonString = String(data: data, encoding: .utf8) {
                debugPrint("Response: \(jsonString.prefix(500))")
            } else {
                debugPrint("Response: (non-utf8 body)")
            }
            #endif
            throw NetworkError.decodingFailed(decodingError.localizedDescription)
        }
    }

    private func buildRequest(from endpoint: Endpoint) throws -> URLRequest {
        var components = URLComponents(string: endpoint.baseURL + endpoint.path)
        if !endpoint.queryParameters.isEmpty {
            components?.queryItems = endpoint.queryParameters.map {
                URLQueryItem(name: $0.key, value: $0.value)
            }
        }

        guard let url = components?.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers
        request.timeoutInterval = 30

        if let body = endpoint.body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        return request
    }
}
