// swift-tools-version: 6.0
import PackageDescription

// The logic behind CoreWLAN, apart from the framework's own classes: what a
// Wi-Fi platform reports, how requests to it are waited for and its changes
// told, how networks are filtered and merged, how security and PHY modes map
// to the framework's numbers, error codes, and how credentials are kept. It
// uses FoundationEssentials where the platform has it. CoreWLAN builds on it
// and other packages can use it on its own.
let package = Package(
    name: "CoreWLANPrivate",
    platforms: [.macOS(.v15), .iOS(.v18), .tvOS(.v18), .watchOS(.v11)],
    products: [
        .library(name: "CoreWLANPrivate", targets: ["CoreWLANPrivate"]),
    ],
    targets: [
        .target(name: "CoreWLANPrivate", swiftSettings: [.swiftLanguageMode(.v5)]),
        .testTarget(name: "CoreWLANPrivateTests", dependencies: ["CoreWLANPrivate"]),
    ]
)
