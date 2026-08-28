// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "mac-dev-island",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "mdi", targets: ["MacDevIsland"])
    ],
    targets: [
        .executableTarget(
            name: "MacDevIsland",
            path: "Sources/MacDevIsland"
        ),
        .testTarget(
            name: "MacDevIslandTests",
            dependencies: ["MacDevIsland"],
            path: "Tests/MacDevIslandTests"
        )
    ]
)
