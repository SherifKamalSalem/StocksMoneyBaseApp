import SwiftUI
import StocksListFeature
import StockDetailFeature
import Navigation
import Core
import Networking
import Factory

struct AppRootView: View {

    @StateObject private var appCoordinator: AppCoordinator
    @StateObject private var stocksListCoordinator: StocksListCoordinator

    init() {
        let coordinator = AppCoordinator()
        _appCoordinator = StateObject(wrappedValue: coordinator)
        _stocksListCoordinator = StateObject(wrappedValue: StocksListCoordinator(router: coordinator))
    }

    var body: some View {
        NavigationStack(path: $appCoordinator.path) {
            StocksListRootView(appCoordinator: appCoordinator)
                .navigationDestination(for: AppRoute.self) { route in
                    destinationView(for: route)
                }
        }
        .sheet(item: $appCoordinator.presentedSheet) { sheet in
            sheetView(for: sheet)
        }
        .fullScreenCover(item: $appCoordinator.fullScreenCover) { sheet in
            sheetView(for: sheet)
        }
    }

    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .stocksList:
            StocksListView(coordinator: stocksListCoordinator)

        case .stockDetail(let stock):
            StockDetailView(
                viewModel: makeStockDetailViewModel(stock: stock)
            )
        }
    }

    @ViewBuilder
    private func sheetView(for sheet: Sheet) -> some View {
        switch sheet {
        case .search:
            EmptyView()
        }
    }

    private func makeStockDetailViewModel(stock: Stock) -> StockDetailViewModel {
        let networkService = Container.shared.networkService()
        let repository = StockDetailRepositoryImpl(networkService: networkService)
        let useCase = FetchStockDetailUseCase(repository: repository)
        return StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)
    }
}

// FIXME: extract this to separate coordinator
