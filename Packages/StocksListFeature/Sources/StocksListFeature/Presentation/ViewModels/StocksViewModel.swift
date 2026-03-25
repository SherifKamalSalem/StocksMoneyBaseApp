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

    public var errorMessage: String {
        if let stocksError = error as? StocksError {
            return stocksError.userMessage
        }
        return error?.localizedDescription ?? "Something went wrong. Please try again."
    }

    private let fetchStocksUseCase: FetchStocksUseCaseProtocol
    private let filterUseCase = FilterStocksUseCase()
    private var refreshTask: Task<Void, Never>?
    private let refreshInterval: Duration
    private let sleep: @Sendable (Duration) async throws -> Void

    public weak var delegate: StocksViewModelDelegate?

    public init(
        fetchStocksUseCase: FetchStocksUseCaseProtocol,
        refreshInterval: Duration = .seconds(8),
        sleep: @escaping @Sendable (Duration) async throws -> Void = { duration in
            try await Task.sleep(for: duration)
        }
    ) {
        self.fetchStocksUseCase = fetchStocksUseCase
        self.refreshInterval = refreshInterval
        self.sleep = sleep
    }

    deinit {
        MainActor.assumeIsolated {
            stopAutoRefresh()
        }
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
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await sleep(refreshInterval)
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

