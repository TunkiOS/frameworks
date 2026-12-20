// swift-tools-version: 6.0
import PackageDescription

// The logic and state behind CoreImage, apart from the framework's own
// classes: pixel buffers and bitmap formats, image recipes that render any
// rectangle on the CPU, the compositing operators, blurs, and the catalog of
// built-in filters with their attributes. CoreImage builds on it, and other
// packages can use it on its own.
let package = Package(
    name: "CoreImagePrivate",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v9)],
    products: [
        .library(name: "CoreImagePrivate", targets: ["CoreImagePrivate"]),
    ],
    targets: [
        .target(name: "CoreImagePrivate", swiftSettings: [.swiftLanguageMode(.v5)]),
        .testTarget(name: "CoreImagePrivateTests", dependencies: ["CoreImagePrivate"]),
    ]
)
