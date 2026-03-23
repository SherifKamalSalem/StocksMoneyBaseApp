import SwiftUI
import Core
import DesignSystem
import Navigation
import Networking

public struct StocksListView: View {

    @ObservedObject private var coordinator: StocksListCoordinator

    public init(coordinator: StocksListCoordinator) {
        self.coordinator = coordinator
    }

    public var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            if coordinator.stocksViewModel.isLoading && coordinator.stocksViewModel.stocks.isEmpty {
                SkeletonStocksListView(itemCount: 8)
            } else if coordinator.stocksViewModel.showError && coordinator.stocksViewModel.stocks.isEmpty {
                ErrorView(
                    message: (coordinator.stocksViewModel.error as? NetworkError)?.userMessage ?? coordinator.stocksViewModel.error?.localizedDescription ?? "An error occurred",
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
                                price: formatPrice(stock.regularMarketPrice, currency: stock.currency),
                                change: formatChange(stock.regularMarketChange),
                                changePercent: formatChangePercent(stock.regularMarketChangePercent),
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
        .navigationTitle("Stocks")
        .navigationBarTitleDisplayMode(.large)
        .searchable(
            text: Binding(
                get: { coordinator.stocksViewModel.searchQuery },
                set: { coordinator.stocksViewModel.searchQuery = $0 }
            ),
            prompt: "Search by name or symbol"
        )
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

    // MARK: - Formatters

    private static let currencyFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter
    }()

    private static let changeFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.positivePrefix = "+"
        return formatter
    }()

    private static let percentFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.positivePrefix = "+"
        formatter.positiveSuffix = "%"
        formatter.negativeSuffix = "%"
        return formatter
    }()

    private func formatPrice(_ price: Double, currency: String?) -> String {
        let formatter = Self.currencyFormatter
        formatter.currencyCode = currency ?? "USD"
        return formatter.string(from: NSNumber(value: price)) ?? "$\(price)"
    }

    private func formatChange(_ change: Double) -> String {
        Self.changeFormatter.string(from: NSNumber(value: change)) ?? "\(change)"
    }

    private func formatChangePercent(_ percent: Double) -> String {
        Self.percentFormatter.string(from: NSNumber(value: percent)) ?? "\(percent)%"
    }
}

#Preview {
    NavigationStack {
        StocksListView(
            coordinator: StocksListCoordinator(
                router: AppCoordinator()
            )
        )
    }
}
