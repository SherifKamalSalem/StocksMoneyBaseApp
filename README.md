# StocksMoneyBaseApp

iOS stocks app for the Moneybase take-home assessment.

## Setup

1. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`
2. Replace `YOUR_RAPIDAPI_KEY` with your real RapidAPI key
3. Open the project in Xcode 15+
4. Build & run (iOS 17+)

The app reads `RAPIDAPI_KEY` from the generated app Info.plist first and falls back to an environment variable for local/test scenarios.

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

## Testing

Swift Testing framework (`@Test`, `#expect`). Covers view models, use cases, mappers, and networking error handling.
