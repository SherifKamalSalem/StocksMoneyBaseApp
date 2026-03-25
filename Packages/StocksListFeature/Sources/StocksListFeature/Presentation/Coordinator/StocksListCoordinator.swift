import Foundation
import Core
import Navigation

@MainActor
public final class StocksListCoordinator: ObservableObject {

    private let router: Router
    public let stocksViewModel: StocksViewModel

    public init(router: Router, stocksViewModel: StocksViewModel) {
        self.router = router
        self.stocksViewModel = stocksViewModel
        self.stocksViewModel.delegate = self
    }
}

extension StocksListCoordinator: StocksViewModelDelegate {

    public func stocksViewModel(_ viewModel: StocksViewModel, didSelect stock: Core.Stock) {
        router.navigate(to: .stockDetail(stock))
    }
}
