// swift-tools-version: 6.0
import PackageDescription

// Native macOS tests for the representation logic of the Swift API. The
// framework itself is built with
// Scripts/build-implemented-framework.sh CoreTransferable.
let package = Package(
    name: "CoreTransferable",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "CoreTransferable", path: "Sources/Overlay"),
        .testTarget(name: "CoreTransferableTests", dependencies: ["CoreTransferable"], path: "Tests")
    ],
    swiftLanguageModes: [.v5]
)
