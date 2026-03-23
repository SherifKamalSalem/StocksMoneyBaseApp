import SwiftUI
import Core
import DesignSystem
import Navigation

public struct StocksListRootView: View {

    @ObservedObject private var appCoordinator: AppCoordinator
    @StateObject private var featureCoordinator: StocksListCoordinator

    public init(appCoordinator: AppCoordinator) {
        self.appCoordinator = appCoordinator
        self._featureCoordinator = StateObject(wrappedValue: StocksListCoordinator(router: appCoordinator))
    }

    public var body: some View {
        StocksListView(coordinator: featureCoordinator)
    }
}
