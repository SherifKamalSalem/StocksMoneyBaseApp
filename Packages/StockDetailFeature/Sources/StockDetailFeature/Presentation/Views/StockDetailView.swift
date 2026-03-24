import SwiftUI
import Core
import DesignSystem
import Networking

public struct StockDetailView: View {

    @Bindable private var viewModel: StockDetailViewModel

    public init(viewModel: StockDetailViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            AppColors.background
                .ignoresSafeArea()

            if viewModel.isLoading && viewModel.stockDetail == nil {
                LoadingView(message: "Loading stock details...")
            } else {
                ScrollView {
                    VStack(spacing: AppSpacing.lg) {
                        headerSection
                        priceSection

                        if viewModel.stockDetail != nil {
                            metricsSection
                        }
                    }
                    .padding(AppSpacing.md)
                }
            }
        }
        .navigationTitle(viewModel.stock.symbol)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDetail()
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("Retry") {
                Task { await viewModel.loadDetail() }
            }
            Button("OK", role: .cancel) {
                viewModel.dismissError()
            }
        } message: {
            Text((viewModel.error as? NetworkError)?.userMessage ?? viewModel.error?.localizedDescription ?? "An error occurred")
        }
    }

    private var headerSection: some View {
        VStack(spacing: AppSpacing.xs) {
            Text(viewModel.stock.symbol)
                .font(AppTypography.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(AppColors.primary)
                .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.medium))

            Text(viewModel.displayName)
                .font(AppTypography.title2)
                .foregroundStyle(AppColors.textPrimary)
                .multilineTextAlignment(.center)

            Text(viewModel.exchange)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(viewModel.displayName), \(viewModel.exchange)")
    }

    private var priceSection: some View {
        VStack(spacing: AppSpacing.xs) {
            Text(viewModel.formattedPrice)
                .font(AppTypography.largeTitle)
                .foregroundStyle(AppColors.textPrimary)

            HStack(spacing: AppSpacing.xs) {
                Image(systemName: changeIcon)
                    .font(.system(size: 14, weight: .bold))

                Text("\(viewModel.formattedChange) (\(viewModel.formattedChangePercent))")
                    .font(AppTypography.headline)
            }
            .foregroundStyle(changeColor)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(changeColor.opacity(0.12))
            )
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.lg)
        .background(AppColors.backgroundCard)
        .clipShape(RoundedRectangle(cornerRadius: AppCornerRadius.large))
        .shadow(color: AppColors.shadow, radius: 4, x: 0, y: 2)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Price \(viewModel.formattedPrice), change \(viewModel.formattedChange), \(viewModel.formattedChangePercent)")
    }

    private var metricsSection: some View {
        VStack(spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                MetricCardView(title: "Market Cap", value: viewModel.formattedMarketCap, icon: "chart.bar.fill")
                MetricCardView(title: "Volume", value: viewModel.formattedVolume, icon: "waveform.path.ecg")
            }

            HStack(spacing: AppSpacing.sm) {
                MetricCardView(title: "52W High", value: viewModel.formattedFiftyTwoWeekHigh, icon: "arrow.up")
                MetricCardView(title: "52W Low", value: viewModel.formattedFiftyTwoWeekLow, icon: "arrow.down")
            }

            MetricCardView(title: "52 Week Range", value: viewModel.fiftyTwoWeekRange, icon: "arrow.left.arrow.right")
        }
    }

    private var changeColor: Color {
        AppColors.changeColor(for: viewModel.changeValue)
    }

    private var changeIcon: String {
        if viewModel.changeValue > 0 { return "arrow.up.right" }
        if viewModel.changeValue < 0 { return "arrow.down.right" }
        return "minus"
    }
}

#Preview {
    NavigationStack {
        StockDetailView(
            viewModel: StockDetailViewModel(
                stock: Stock.mock(),
                fetchStockDetailUseCase: PreviewFetchStockDetailUseCase()
            )
        )
    }
}

private struct PreviewFetchStockDetailUseCase: FetchStockDetailUseCaseProtocol {
    func execute(symbol: String) async throws -> StockDetail {
        StockDetail.mock()
    }
}
