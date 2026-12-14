// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "OctoSwitch",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "OctoSwitchCore"),
        .executableTarget(name: "OctoSwitch", dependencies: ["OctoSwitchCore"]),
        .testTarget(name: "OctoSwitchCoreTests", dependencies: ["OctoSwitchCore"]),
    ]
)
