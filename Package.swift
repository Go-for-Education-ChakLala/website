// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Chaklala",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/Ignite-Swift/Ignite.git", exact: "0.7.2")
    ],
    targets: [
        .executableTarget(
            name: "Chaklala",
            dependencies: [
                .product(name: "Ignite", package: "Ignite")
            ],
            path: "Sources"
        )
    ]
)
