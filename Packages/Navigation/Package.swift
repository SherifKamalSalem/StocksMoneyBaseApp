// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Navigation",
    platforms: [.iOS(.v17)],
    products: [
        .library(
            name: "Navigation",
            targets: ["Navigation"]
        ),
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../Networking"),
        .package(url: "https://github.com/hmlongco/Factory", from: "2.3.0"),
    ],
    targets: [
        .target(
            name: "Navigation",
            dependencies: [
                "Core",
                "Networking",
                "Factory",
            ]
        ),
        .testTarget(
            name: "NavigationTests",
            dependencies: ["Navigation"]
        ),
    ]
)
