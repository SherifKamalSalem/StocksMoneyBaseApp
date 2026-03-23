// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "StocksListFeature",
    platforms: [.iOS(.v17)],
    products: [
        .library(
            name: "StocksListFeature",
            targets: ["StocksListFeature"]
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
            name: "StocksListFeature",
            dependencies: [
                "Core",
                "Networking",
                "DesignSystem",
                "Navigation",
            ]
        ),
        .testTarget(
            name: "StocksListFeatureTests",
            dependencies: ["StocksListFeature"]
        ),
    ]
)
