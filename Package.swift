// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GHTokenManager",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "GHTMCore"),
        .executableTarget(name: "GHTokenManager", dependencies: ["GHTMCore"]),
        .testTarget(name: "GHTMCoreTests", dependencies: ["GHTMCore"]),
    ]
)
