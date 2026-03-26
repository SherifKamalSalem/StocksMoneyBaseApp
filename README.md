# StocksMoneyBaseApp

iOS stocks app for the Moneybase take-home assessment.

## Setup

1. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
2. Replace `YOUR_RAPIDAPI_KEY` with your real RapidAPI key
3. Open the project in Xcode 15+
4. Build & run (iOS 17+)

The app reads `RAPIDAPI_KEY` from the generated app Info.plist first and falls back to an environment variable for local/test scenarios.
and if you have no one please use this
9d19747066mshed5df92f8124691p1f5e16jsnd350fb537562

## Architecture

MVVM + Coordinator with Clean Architecture layers. Each feature is its own SPM package:

- **Core** — shared models and errors
- **Networking** — URLSession network layer, endpoints, DTOs
- **DesignSystem** — colors, typography, spacing, reusable views
- **Navigation** — coordinator and routing abstractions
- **StocksListFeature** — stocks list with search + 8s auto-refresh
- **StockDetailFeature** — detail view with market data

Dependencies are composed in the app root and injected via constructors into coordinators, view models, use cases, and repositories.

## Secrets

- `Config/Secrets.xcconfig` is gitignored and should stay local only.
- `Config/AppConfig.xcconfig` includes that local file when present.
- Never commit a real API key to source control.
- If a key is ever committed, rotate it immediately and rewrite Git history before pushing again.

## Known API Limitation

The **`stock/v2/get-summary`** endpoint used by the Stock Detail screen is **deprecated** on the Yahoo Finance RapidAPI and no longer returns data.

The endpoint has been implemented correctly in the codebase (see `StocksEndpoint.getStockDetail`), including proper request construction, DTO mapping, and error handling — however, the API itself returns 204 empty responses because it has been retired by the provider.

**Evidence:**

**Reference:** [Yahoo Finance API — stock/v2/get-summary Playground](https://rapidapi.com/apidojo/api/yahoo-finance1/playground/apiendpoint_ef6248fb-33e7-42ea-a8a6-58a7ef7f2177)

The app handles this gracefully: when the detail endpoint fails with a `dataNotFound` error, `StockDetailViewModel` falls back to displaying the data already available from the list snapshot (price, change, symbol, name).

## Testing

Swift Testing framework (`@Test`, `#expect`). Covers view models, use cases, mappers, and networking error handling.
