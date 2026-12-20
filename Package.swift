// swift-tools-version: 6.1
import PackageDescription

// Every framework is one library product, named for the framework, that holds
// its Swift logic (the Private target, where it has one: Frameworks/<Name>/Private)
// and its Objective-C interface (the target of the same name as the framework,
// Frameworks/<Name>/include and Sources). The Objective-C interface is built
// on Apple platforms with the `ObjC` trait, which is on by default; without
// it, or on any other platform, only the Private targets compile.
//
//     swift build --disable-default-traits    # the Private targets alone
//
// The Objective-C frameworks are Swift classes implemented with
// `@objc @implementation` over the headers, so their targets read the headers
// as the Swift module's own (`-import-underlying-module`).

let root = Context.packageDirectory
let apple: [Platform] = [.macOS, .iOS, .tvOS, .watchOS, .visionOS, .macCatalyst]

struct Framework {
    var name: String
    /// Frameworks of this package it is built over.
    var dependencies: [String] = []
    /// Whether Frameworks/<Name>/Private holds the logic as a Swift module.
    var hasPrivate = false
    /// Whether it reaches the platform layer (the CTKP module).
    var usesPlatform = false
    /// Whether Sources/Constants.m defines its exported constants.
    var hasConstants = false
}

let frameworks = [
    Framework(name: "QuartzCore", hasPrivate: true, hasConstants: true),
    Framework(name: "AppKit", dependencies: ["QuartzCore"]),
    Framework(name: "UIKit", dependencies: ["QuartzCore"]),
    Framework(name: "CoreWLAN", hasPrivate: true, usesPlatform: true, hasConstants: true),
    Framework(name: "CoreBluetooth", usesPlatform: true, hasConstants: true),
    Framework(name: "CoreMIDI", usesPlatform: true, hasConstants: true),
    Framework(name: "MobileWiFi", usesPlatform: true),
]

var products: [Product] = []
var targets: [Target] = []

for framework in frameworks {
    let name = framework.name
    let directory = "Frameworks/\(name)"
    var umbrellaDependencies: [Target.Dependency] = []

    if framework.hasPrivate {
        targets.append(.target(
            name: "\(name)Private",
            path: "\(directory)/Private/Sources/\(name)Private",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ))
        targets.append(.testTarget(
            name: "\(name)PrivateTests",
            dependencies: [.target(name: "\(name)Private")],
            path: "\(directory)/Private/Tests/\(name)PrivateTests"
        ))
        umbrellaDependencies.append(.target(name: "\(name)Private"))
    }

    #if canImport(Darwin)
    // The Objective-C targets exist only where an Apple SDK does.
    var dependencies: [Target.Dependency] = []
    if framework.hasPrivate { dependencies.append(.target(name: "\(name)Private")) }
    for other in framework.dependencies { dependencies.append(.target(name: other)) }
    if framework.usesPlatform { dependencies.append(.product(name: "CTKP", package: "Platform")) }

    var excluded: [String] = []
    if framework.hasConstants {
        // Constants.m is a target of its own, as a target is one language.
        targets.append(.target(
            name: "\(name)Constants",
            path: "\(directory)/Sources",
            sources: ["Constants.m"],
            publicHeadersPath: ".",
            cSettings: [.headerSearchPath("../include")]
        ))
        dependencies.append(.target(name: "\(name)Constants"))
        excluded.append("Constants.m")
    }
    let headers = ([name] + framework.dependencies).flatMap { ["-Xcc", "-I\(root)/Frameworks/\($0)/include"] }
    targets.append(.target(
        name: name,
        dependencies: dependencies,
        path: "\(directory)/Sources",
        exclude: excluded,
        swiftSettings: [
            .swiftLanguageMode(.v5),
            .unsafeFlags(["-import-underlying-module"] + headers),
        ]
    ))
    umbrellaDependencies.append(.target(name: name, condition: .when(traits: ["ObjC"])))
    #endif

    // The umbrella reads the framework's headers as the target does.
    #if canImport(Darwin)
    let umbrellaFlags: [SwiftSetting] = [.unsafeFlags(["-Xcc", "-I\(root)/Frameworks/\(name)/include"])]
    #else
    let umbrellaFlags: [SwiftSetting] = []
    #endif
    targets.append(.target(
        name: "\(name)Kit",
        dependencies: umbrellaDependencies,
        path: "\(directory)/Kit",
        swiftSettings: umbrellaFlags + [.define("OBJC", .when(platforms: apple, traits: ["ObjC"]))]
    ))
    products.append(.library(name: name, targets: ["\(name)Kit"]))
}

let package = Package(
    name: "Frameworks",
    platforms: [.macOS(.v15), .iOS(.v18), .tvOS(.v18), .watchOS(.v11)],
    products: products,
    traits: [
        .trait(name: "ObjC", description: "Build the Objective-C frameworks, on Apple platforms."),
        .default(enabledTraits: ["ObjC"]),
    ],
    dependencies: [
        .package(url: "https://github.com/TunkiOS/Platform.git", branch: "main"),
    ],
    targets: targets
)
