import Core
import SwiftUI

@MainActor
public final class AppCoordinator: ObservableObject, Router {

    @Published public var path = NavigationPath()

    @Published public var presentedSheet: Sheet?

    @Published public var fullScreenCover: Sheet?

    public init() {}

    public func navigate(to route: AppRoute) {
        switch route {
        case .stocksList:
            popToRoot()
        case .stockDetail:
            path.append(route)
        }
    }

    public func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    public func popToRoot() {
        path = NavigationPath()
    }

    public func present(sheet: Sheet) {
        presentedSheet = sheet
    }

    public func dismiss() {
        if presentedSheet != nil {
            presentedSheet = nil
        } else if fullScreenCover != nil {
            fullScreenCover = nil
        }
    }

    public func presentFullScreen(_ sheet: Sheet) {
        fullScreenCover = sheet
    }

    public func asRouter() -> AnyRouter {
        AnyRouter(self)
    }
}
