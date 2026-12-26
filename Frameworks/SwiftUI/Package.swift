// swift-tools-version: 6.1
import CompilerPluginSupport
import PackageDescription

// SwiftUI.framework's sources: SwiftUI and SwiftUICore, over the AttributeGraph
// and RenderBox private frameworks. The other frameworks' folders are linked
// into Sources/, so one package builds the whole stack; Scripts/build-swiftui.sh
// builds it for each platform and links the objects into SwiftUI.framework and,
// for SwiftUICore and what is under it, SwiftUICore.framework.
// Only Darwin targets are supported.

let release = 2024

// Availability names the sources use, each standing for the oldest systems
// the framework supports, since it is built for apps of any deployment target.
let availabilityNames = [
    "SwiftUI_v1_0", "SwiftUI_v1_4", "SwiftUI_v2_0", "SwiftUI_iOS_v2_0", "SwiftUI_macOS_v2_0",
    "SwiftUI_tvOS_v2_0", "SwiftUI_v2_1", "SwiftUI_v2_3", "SwiftUI_v3_0", "SwiftUI_iOS_v3_0",
    "SwiftUI_macOS_v3_0", "SwiftUI_v3_2", "SwiftUI_v3_4", "SwiftUI_v4_0", "SwiftUI_iOS_v4_0",
    "SwiftUI_tvOS_v4_0", "SwiftUI_watchOS_v4_0", "SwiftUI_v4_1", "SwiftUI_v4_4", "SwiftUI_v5_0",
    "SwiftUI_tvOS_v5_0", "SwiftUI_watchOS_v5_0", "SwiftUI_v5_1", "SwiftUI_v5_2", "SwiftUI_v5_4",
    "SwiftUI_v5_5", "SwiftUI_v6_0", "SwiftUI_tvOS_v6_0", "SwiftUI_v7_0", "SwiftUI_v8_0",
]
let oldest = "iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, visionOS 1.0"

let cSettings: [CSetting] = [
    .define("NDEBUG", .when(configuration: .release)),
    .define("SWIFTUI"),
    .define("SWIFTUI_LINK_COREUI", to: "0"),
    .define("SWIFTUI_LINK_BACKLIGHTSERVICES", to: "0", .when(platforms: [.iOS, .visionOS])),
    .unsafeFlags(["-ftyped-memory-operations", "-fmodules"]),
]
let cxxSettings: [CXXSetting] = [
    .define("NDEBUG", .when(configuration: .release)),
    .define("SWIFTUI"),
    .define("SWIFTUI_LINK_COREUI", to: "0"),
    .define("SWIFTUI_LINK_BACKLIGHTSERVICES", to: "0", .when(platforms: [.iOS, .visionOS])),
    .unsafeFlags(["-ftyped-memory-operations", "-ftyped-cxx-new-delete", "-fcxx-modules"]),
]
// Every Swift module is built with library evolution, as the system's are.
let evolution: SwiftSetting = .unsafeFlags(["-enable-library-evolution", "-no-verify-emitted-module-interface"])
var swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("BareSlashRegexLiterals"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("InferSendableFromCaptures"),
    .enableExperimentalFeature("Extern"),
    .unsafeFlags(["-Xfrontend", "-unavailable-decl-optimization=stub"]),
    .unsafeFlags(["-Xfrontend", "-experimental-spi-only-imports"]),
    .unsafeFlags(["-Xfrontend", "-enable-private-imports"]),
    .unsafeFlags(["-index-ignore-system-modules"]),
    .swiftLanguageMode(.v5),
    .define("SWIFTUI"),
    .define("SWIFTUI_RELEASE_\(release)"),
    evolution,
]
for year in 2021 ... release {
    swiftSettings.append(.define("SWIFTUI_SUPPORT_\(year)_API"))
}
for name in availabilityNames {
    swiftSettings.append(.enableExperimentalFeature("AvailabilityMacro=\(name):\(oldest)"))
}
swiftSettings.append(.enableExperimentalFeature("AvailabilityMacro=_distantFuture:iOS 99.0, macOS 99.0, tvOS 99.0, watchOS 99.0, visionOS 99.0"))

// The swift-runtime-headers checkout Scripts/build-swiftui.sh fetches.
let runtimeHeaders = "\(Context.packageDirectory)/../AttributeGraph/Submodules/swift-runtime-headers"

// SwiftUICore's symbols are SwiftUI's, as the system's SwiftUICore's are.
let coreSwiftSettings: [SwiftSetting] = swiftSettings + [
    .unsafeFlags(["-module-abi-name", "SwiftUI"]),
    .unsafeFlags(["-import-underlying-module"]),
]
let uiSwiftSettings: [SwiftSetting] = swiftSettings + [.unsafeFlags(["-import-underlying-module"])]
let helperCSettings: [CSetting] = cSettings + [.headerSearchPath("../SwiftUI_SPI")]

let package = Package(
    name: "SwiftUI",
    platforms: [.iOS(.v18), .macOS(.v15), .macCatalyst(.v18), .tvOS(.v18), .watchOS(.v10), .visionOS(.v2)],
    products: [
        .library(name: "SwiftUI", targets: ["SwiftUI"]),
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "603.0.0"),
    ],
    targets: [
        // AttributeGraph (Frameworks/AttributeGraph)
        .target(name: "Platform"),
        .target(name: "Utilities", dependencies: ["Platform"]),
        .target(name: "AttributeGraphCxxSwiftSupport"),
        .target(
            name: "AttributeGraphCxx",
            dependencies: ["Platform", "Utilities", "AttributeGraphCxxSwiftSupport"],
            cxxSettings: [
                .headerSearchPath(""),
                .headerSearchPath("internalInclude"),
                .unsafeFlags([
                    "-static", "-DCOMPILED_WITH_SWIFT", "-DPURE_BRIDGING_MODE",
                    "-isystem", "\(runtimeHeaders)/include",
                    "-isystem", "\(runtimeHeaders)/stdlib/include",
                    "-isystem", "\(runtimeHeaders)/stdlib/public/SwiftShims",
                ]),
            ],
            linkerSettings: [.linkedLibrary("swiftDemangle")]
        ),
        .target(
            name: "AttributeGraph",
            dependencies: ["AttributeGraphCxx"],
            swiftSettings: [.enableExperimentalFeature("Extern"), evolution],
            linkerSettings: [.linkedLibrary("c++")]
        ),

        // RenderBox (Frameworks/RenderBox)
        .target(
            name: "RenderBoxCxx",
            publicHeadersPath: "include",
            cSettings: [.headerSearchPath(".")],
            cxxSettings: [.headerSearchPath(".")]
        ),
        .target(
            name: "RenderBox",
            dependencies: ["RenderBoxCxx"],
            swiftSettings: [.swiftLanguageMode(.v5), .enableUpcomingFeature("InternalImportsByDefault"), evolution]
        ),

        // SwiftUICore (Frameworks/SwiftUICore)
        .target(
            name: "SwiftUI_SPI",
            dependencies: ["RenderBox"],
            resources: [.process("Resources/CoreDateProvider.strings")],
            publicHeadersPath: ".",
            cSettings: cSettings,
            cxxSettings: cxxSettings,
            linkerSettings: [.linkedLibrary("MobileGestalt")]
        ),
        .macro(
            name: "SwiftUIMacros",
            dependencies: [
                .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
                .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
            ],
            swiftSettings: swiftSettings
        ),
        .target(
            name: "SwiftUICore",
            dependencies: ["SwiftUI_SPI", "SwiftUIMacros", "AttributeGraph", "RenderBox"],
            cSettings: cSettings,
            cxxSettings: cxxSettings,
            swiftSettings: coreSwiftSettings,
            linkerSettings: [.linkedLibrary("c++")]
        ),

        // SwiftUI (Frameworks/SwiftUI)
        // Finger scrolling's velocity, coasting and rubber band, shared with
        // AppKit's touch scrolling: AppKitPrivate's source, built here as a
        // module of SwiftUI's own that SwiftUI imports internally.
        .target(name: "ScrollPhysics", swiftSettings: [.swiftLanguageMode(.v5), evolution]),
        .target(
            name: "CSwiftUI",
            publicHeadersPath: ".",
            cSettings: helperCSettings,
            cxxSettings: cxxSettings,
            linkerSettings: [.linkedFramework("ApplicationServices", .when(platforms: [.macOS]))]
        ),
        .target(
            name: "SwiftUI",
            dependencies: ["SwiftUICore", "SwiftUIMacros", "CSwiftUI", "ScrollPhysics"],
            resources: [.process("Resources/mac-materials.json")],
            cSettings: cSettings,
            cxxSettings: cxxSettings,
            swiftSettings: uiSwiftSettings,
            linkerSettings: [
                // Objective-C categories in the static CSwiftUI must reach the framework.
                .unsafeFlags(["-Xlinker", "-ObjC"]),
                .linkedFramework("CoreServices", .when(platforms: [.iOS, .visionOS])),
                .linkedLibrary("Accessibility", .when(platforms: [.iOS, .visionOS])),
            ]
        ),
    ],
    cxxLanguageStandard: .cxx20
)
