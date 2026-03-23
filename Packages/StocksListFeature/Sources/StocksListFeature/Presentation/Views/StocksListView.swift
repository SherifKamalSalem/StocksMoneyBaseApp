import SwiftUI
import Core
import DesignSystem
import Navigation

public struct StocksListView: View {

    @ObservedObject private var coordinator: StocksListCoordinator

    public init(coordinator: StocksListCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        Group {
            if coordinator.stocksViewModel.stocks.isEmpty {
                content
            } else {
                content
                    .searchable(
                        text: Binding(
                            get: { coordinator.stocksViewModel.searchQuery },
                            set: { coordinator.stocksViewModel.searchQuery = $0 }
                        ),
                        prompt: "Search by name or symbol"
                    )
            }
        }
        .navigationTitle("Stocks")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await coordinator.stocksViewModel.loadStocks()
        }
        .onAppear {
            coordinator.stocksViewModel.startAutoRefresh()
        }
        .onDisappear {
            coordinator.stocksViewModel.stopAutoRefresh()
        }
    }

    private var content: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            if coordinator.stocksViewModel.isLoading && coordinator.stocksViewModel.stocks.isEmpty {
                SkeletonStocksListView(itemCount: 8)
            } else if coordinator.stocksViewModel.showError && coordinator.stocksViewModel.stocks.isEmpty {
                ErrorView(
                    message: coordinator.stocksViewModel.errorMessage,
                    retryAction: {
                        Task {
                            await coordinator.stocksViewModel.loadStocks()
                        }
                    }
                )
            } else if coordinator.stocksViewModel.filteredStocks.isEmpty && !coordinator.stocksViewModel.searchQuery.isEmpty {
                EmptyStateView(
                    icon: "chart.line.downtrend.xyaxis",
                    title: "No Stocks Found",
                    subtitle: "No stocks match \"\(coordinator.stocksViewModel.searchQuery)\". Try a different keyword.",
                    actionTitle: "Clear Search",
                    action: {
                        coordinator.stocksViewModel.searchQuery = ""
                    }
                )
            } else if coordinator.stocksViewModel.stocks.isEmpty {
                EmptyStateView(
                    icon: "chart.bar.xaxis",
                    title: "No Stocks",
                    subtitle: "Unable to load stock data. Please try again.",
                    actionTitle: "Retry",
                    action: {
                        Task {
                            await coordinator.stocksViewModel.loadStocks()
                        }
                    }
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: AppSpacing.sm) {
                        ForEach(coordinator.stocksViewModel.filteredStocks) { stock in
                            StockCardView(
                                symbol: stock.symbol,
                                name: stock.shortName,
                                price: MarketValueFormatter.currency(stock.regularMarketPrice, currencyCode: stock.currency),
                                change: MarketValueFormatter.signedNumber(stock.regularMarketChange),
                                changePercent: MarketValueFormatter.signedPercent(stock.regularMarketChangePercent),
                                changeValue: stock.regularMarketChangePercent,
                                onTap: {
                                    coordinator.stocksViewModel.selectStock(stock)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.xs)
                }
            }
        }
    }
}

#Preview {
    let previewViewModel = StocksViewModel(fetchStocksUseCase: PreviewFetchStocksUseCase())
    let previewCoordinator = StocksListCoordinator(router: AppCoordinator(), stocksViewModel: previewViewModel)

    NavigationStack {
        StocksListView(coordinator: previewCoordinator)
    }
}

private struct PreviewFetchStocksUseCase: FetchStocksUseCaseProtocol {
    func execute() async throws -> [Stock] {
        Stock.mockList
    }
}
