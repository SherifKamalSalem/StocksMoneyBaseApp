import Foundation
import Core

public protocol StocksViewModelDelegate: AnyObject, Sendable {
    @MainActor func stocksViewModel(_ viewModel: StocksViewModel, didSelect stock: Stock)
}

@Observable
@MainActor
public final class StocksViewModel {

    public private(set) var stocks: [Stock] = []
    public private(set) var filteredStocks: [Stock] = []
    public private(set) var isLoading = false
    public private(set) var error: Error?
    public var showError = false

    public var searchQuery: String = "" {
        didSet { applyFilter() }
    }

    private let fetchStocksUseCase: FetchStocksUseCaseProtocol
    private let filterUseCase = FilterStocksUseCase()
    private var refreshTask: Task<Void, Never>?

    public weak var delegate: StocksViewModelDelegate?

    public init(fetchStocksUseCase: FetchStocksUseCaseProtocol) {
        self.fetchStocksUseCase = fetchStocksUseCase
    }

    deinit {
        stopAutoRefresh()
    }

    public func loadStocks() async {
        isLoading = true

        do {
            stocks = try await fetchStocksUseCase.execute()
            applyFilter()
            error = nil
            showError = false
        } catch {
            self.error = error
            self.showError = true
        }

        isLoading = false
    }

    public func startAutoRefresh() {
        stopAutoRefresh()
        // 8s refresh interval
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(8))
                guard !Task.isCancelled else { break }
                await self?.refreshStocks()
            }
        }
    }

    public func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    public func selectStock(_ stock: Stock) {
        delegate?.stocksViewModel(self, didSelect: stock)
    }

    public func dismissError() {
        showError = false
        error = nil
    }

    private func refreshStocks() async {
        do {
            stocks = try await fetchStocksUseCase.execute()
            applyFilter()
        } catch {
            // Silent refresh — do not show error on auto-refresh failure
            #if DEBUG
            debugPrint("Auto-refresh failed: \(error.localizedDescription)")
            #endif
        }
    }

    private func applyFilter() {
        filteredStocks = filterUseCase.execute(stocks: stocks, query: searchQuery)
    }
}
