import Foundation

public enum Sheet: Identifiable, Hashable {
    case search

    public var id: String {
        switch self {
        case .search:
            return "search"
        }
    }
}
