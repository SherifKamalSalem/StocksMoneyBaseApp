import Foundation

public enum StocksEndpoint: Endpoint {
    case getMarketSummary(region: String = "US")
    case getStockDetail(symbol: String, region: String = "US")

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
            "X-RapidAPI-Key": "YOUR_RAPIDAPI_KEY_HERE", // swap this with your real key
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
