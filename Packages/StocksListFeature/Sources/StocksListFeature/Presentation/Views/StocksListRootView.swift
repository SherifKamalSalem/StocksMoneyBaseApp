import SwiftUI

public struct StocksListRootView: View {

    @ObservedObject private var coordinator: StocksListCoordinator

    public init(coordinator: StocksListCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        StocksListView(coordinator: coordinator)
    }
}
