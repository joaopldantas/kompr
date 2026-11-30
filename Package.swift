// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "Kompr",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "KomprCore", targets: ["KomprCore"]),
        .library(name: "KomprUI", targets: ["KomprUI"]),
        .executable(name: "kompr", targets: ["KomprCLI"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.5.0")
    ],
    targets: [
        .target(name: "KomprCore"),
        .target(
            name: "KomprUI",
            dependencies: ["KomprCore"]
        ),
        .executableTarget(
            name: "KomprCLI",
            dependencies: [
                "KomprCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser")
            ]
        ),
        .testTarget(
            name: "KomprCoreTests",
            dependencies: ["KomprCore"]
        ),
        .testTarget(
            name: "KomprUITests",
            dependencies: ["KomprUI"]
        ),
        .testTarget(
            name: "KomprCLITests",
            dependencies: ["KomprCLI"]
        ),
        .testTarget(
            name: "KomprIntegrationTests",
            dependencies: ["KomprCore"]
        )
    ]
)
