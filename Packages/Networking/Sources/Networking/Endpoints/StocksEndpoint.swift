import Foundation

public enum StocksEndpoint: Endpoint {
    case getMarketSummary(region: String = "US")
    case getStockDetail(symbol: String, region: String = "US")

    private static let rapidAPIKey: String = {
        let bundleValue = Bundle.main.object(forInfoDictionaryKey: "RAPIDAPI_KEY") as? String
        let environmentValue = ProcessInfo.processInfo.environment["RAPIDAPI_KEY"]
        let resolvedValue = [bundleValue, environmentValue]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .first {
                !$0.isEmpty &&
                $0 != "$(RAPIDAPI_KEY)" &&
                $0 != "YOUR_RAPIDAPI_KEY_HERE"
            }

        #if DEBUG
        if resolvedValue == nil {
            debugPrint("Missing RAPIDAPI_KEY configuration. Configure it via Config/Secrets.xcconfig or an environment variable.")
        }
        #endif

        return resolvedValue ?? ""
    }()

    public var baseURL: String {
        "https://apidojo-yahoo-finance-v1.p.rapidapi.com"
    }

    public var path: String {
        switch self {
        case .getMarketSummary:
            return "/market/v2/get-summary"
        case .getStockDetail:
            return "/stock/v2/get-summary"
        }
    }

    public var method: HTTPMethod {
        .get
    }

    public var headers: [String: String] {
        [
            "X-RapidAPI-Key": Self.rapidAPIKey,
            "X-RapidAPI-Host": "apidojo-yahoo-finance-v1.p.rapidapi.com"
        ]
    }

    public var queryParameters: [String: String] {
        switch self {
        case .getMarketSummary(let region):
            return ["region": region]
        case .getStockDetail(let symbol, let region):
            return ["symbol": symbol, "region": region]
        }
    }
}
