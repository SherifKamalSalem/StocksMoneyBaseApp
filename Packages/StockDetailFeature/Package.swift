// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "StockDetailFeature",
    platforms: [.iOS(.v17)],
    products: [
        .library(
            name: "StockDetailFeature",
            targets: ["StockDetailFeature"]
        ),
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../Networking"),
        .package(path: "../DesignSystem"),
        .package(path: "../Navigation"),
    ],
    targets: [
        .target(
            name: "StockDetailFeature",
            dependencies: [
                "Core",
                "Networking",
                "DesignSystem",
                "Navigation",
            ]
        ),
        .testTarget(
            name: "StockDetailFeatureTests",
            dependencies: ["StockDetailFeature"]
        ),
    ]
)
