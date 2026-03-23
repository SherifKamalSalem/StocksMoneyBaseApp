import Foundation
import Core
import Navigation
import Networking
import Factory

@MainActor
public final class StocksListCoordinator: ObservableObject {

    private let router: Router

    public private(set) lazy var stocksViewModel: StocksViewModel = {
        let vm = makeStocksViewModel()
        vm.delegate = self
        return vm
    }()

    public init(router: Router) {
        self.router = router
    }

    private func makeStocksViewModel() -> StocksViewModel {
        let networkService = Container.shared.networkService()
        let repository = StocksRepository(networkService: networkService)
        let fetchStocksUseCase = FetchStocksUseCase(repository: repository)

        return StocksViewModel(
            fetchStocksUseCase: fetchStocksUseCase
        )
    }
}

extension StocksListCoordinator: StocksViewModelDelegate {

    public func stocksViewModel(_ viewModel: StocksViewModel, didSelect stock: Core.Stock) {
        router.navigate(to: .stockDetail(stock))
    }
}
