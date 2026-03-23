# StocksApp

iOS stocks app for the Moneybase take-home assessment.

## Setup

1. Open `StocksApp.xcodeproj` in Xcode 15+
2. Replace `YOUR_RAPIDAPI_KEY_HERE` in `Packages/Networking/Sources/Networking/Endpoints/StocksEndpoint.swift` with your RapidAPI key
3. Build & run (iOS 17+)

## Architecture

MVVM + Coordinator with Clean Architecture layers. Each feature is its own SPM package:

- **Core** — shared models and errors
- **Networking** — URLSession network layer, endpoints, DTOs
- **DesignSystem** — colors, typography, spacing, reusable views
- **Navigation** — coordinator, routing, Factory DI setup
- **StocksListFeature** — stocks list with search + 8s auto-refresh
- **StockDetailFeature** — detail view with market data

DI uses [Factory](https://github.com/hmlongco/Factory). Dependencies injected at coordinator level.

## Testing

Swift Testing framework (`@Test`, `#expect`). Covers viewmodels, use cases, and mocks.
