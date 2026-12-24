// swift-tools-version: 6.0
import PackageDescription

// Native macOS tests for the authorization, subscription, item and player
// logic. The framework itself is built with
// Scripts/build-implemented-framework.sh MusicKit.
let package = Package(
    name: "MusicKit",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "MusicKit", path: "Sources"),
        .testTarget(name: "MusicKitTests", dependencies: ["MusicKit"], path: "Tests")
    ],
    swiftLanguageModes: [.v5]
)
