import SwiftUI
import StocksListFeature
import StockDetailFeature
import Navigation
import Core
import Networking

struct AppRootView: View {

    @StateObject private var appCoordinator: AppCoordinator
    @StateObject private var stocksListCoordinator: StocksListCoordinator
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies = AppDependencies()) {
        let appCoordinator = AppCoordinator()
        let dependencies = dependencies
        let stocksListCoordinator = StocksListCoordinator(
            router: appCoordinator,
            stocksViewModel: dependencies.makeStocksViewModel()
        )

        self.dependencies = dependencies
        _appCoordinator = StateObject(wrappedValue: appCoordinator)
        _stocksListCoordinator = StateObject(wrappedValue: stocksListCoordinator)
    }

    var body: some View {
        NavigationStack(path: $appCoordinator.path) {
            StocksListRootView(coordinator: stocksListCoordinator)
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
            EmptyView()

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
        dependencies.makeStockDetailViewModel(stock: stock)
    }
}

struct AppDependencies {

    private let networkService: NetworkServiceProtocol

    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
    }

    func makeStocksViewModel() -> StocksViewModel {
        let repository = StocksRepository(networkService: networkService)
        let useCase = FetchStocksUseCase(repository: repository)
        return StocksViewModel(fetchStocksUseCase: useCase)
    }

    func makeStockDetailViewModel(stock: Stock) -> StockDetailViewModel {
        let repository = StockDetailRepositoryImpl(networkService: networkService)
        let useCase = FetchStockDetailUseCase(repository: repository)
        return StockDetailViewModel(stock: stock, fetchStockDetailUseCase: useCase)
    }
}
