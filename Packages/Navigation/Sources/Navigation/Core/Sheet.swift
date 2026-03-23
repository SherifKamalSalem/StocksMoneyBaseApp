import Foundation

public enum Sheet: Identifiable, Hashable, Sendable {
    case search

    public var id: String {
        switch self {
        case .search:
            return "search"
        }
    }
}
