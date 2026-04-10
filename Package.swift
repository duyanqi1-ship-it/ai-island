// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AIIsland",
    platforms: [.macOS(.v14)],
    targets: [
        .target(
            name: "AIIslandCore",
            path: "Sources/CodeIslandCore"
        ),
        .executableTarget(
            name: "AIIsland",
            dependencies: ["AIIslandCore"],
            path: "Sources/CodeIsland",
            resources: [
                .copy("Resources")
            ]
        ),
        .executableTarget(
            name: "ai-island-bridge",
            dependencies: ["AIIslandCore"],
            path: "Sources/CodeIslandBridge"
        ),
        .testTarget(
            name: "AIIslandCoreTests",
            dependencies: ["AIIslandCore"],
            path: "Tests/CodeIslandCoreTests"
        ),
        .testTarget(
            name: "AIIslandTests",
            dependencies: ["AIIsland"],
            path: "Tests/CodeIslandTests"
        ),
    ]
)
