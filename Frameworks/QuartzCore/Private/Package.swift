// swift-tools-version: 6.0
import PackageDescription

// The logic and state behind QuartzCore, apart from the framework's own
// classes: animation timing and evaluation, easing curves, springs,
// keyframes, values and their arithmetic, and transactions. QuartzCore
// builds on it, and other packages can use it on its own.
let package = Package(
    name: "QuartzCorePrivate",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9)],
    products: [
        .library(name: "QuartzCorePrivate", targets: ["QuartzCorePrivate"]),
    ],
    targets: [
        .target(name: "QuartzCorePrivate", swiftSettings: [.swiftLanguageMode(.v5)]),
        .testTarget(name: "QuartzCorePrivateTests", dependencies: ["QuartzCorePrivate"]),
    ]
)
