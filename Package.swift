// swift-tools-version: 6.1
import PackageDescription
import Foundation

// Each framework product reexports its Swift logic (where it has a Private
// module) and, on supported Apple platforms, its Objective-C interface and
// Swift implementation. Each Private module is also a direct library product
// for independent Swift consumers. Enable ObjC for the native interface.

struct Framework {
    var name: String
    var dependencies: [String] = []
    var hasPrivate = false
    var privateDependencies: [Target.Dependency] = []
    var privateIsDynamic = false
    var usesPlatform = false
    var hasConstants = false
    /// False while only the shared Swift module exists and the Objective-C interface is pending.
    var hasNativeInterface = true
    var objcPlatforms: [Platform] = [.macOS, .iOS, .macCatalyst]
    /// True when SDK Swift modules outside this package import the framework's Swift module.
    var importedBySDKModules = false
    /// True for a framework whose public interface is C only, which then builds on Linux too.
    var hasPortableNativeInterface = false
    /// Off Apple platforms, a Swift target of C exports over the private module,
    /// with no C headers of its own, in `Sources32`: the 32-bit library's code.
    var hasPortableExports = false
}

// MobileDevicePrivate wraps libimobiledevice and libplist, C libraries of the
// machine found with pkg-config, which every platform that builds it must
// have installed. They are macOS and Linux libraries, so builds for iOS and
// Catalyst destinations leave MobileDevice out (FRAMEWORKS_WITHOUT_MOBILEDEVICE).
let withoutMobileDevice = Context.environment["FRAMEWORKS_WITHOUT_MOBILEDEVICE"] != nil
let libimobiledevice: Target.Dependency = .target(name: "CLibimobiledevice")

// CoreTextPrivate's engine, swift-text, uses HarfBuzz, FreeType and FontConfig,
// C libraries of the machine found with pkg-config. Builds for a target the
// machine has no such libraries for leave it out (FRAMEWORKS_WITHOUT_CORETEXT).
let withoutCoreText = Context.environment["FRAMEWORKS_WITHOUT_CORETEXT"] != nil

// The engine under QTKitPrivate, which loads FFmpeg's libraries, found with pkg-config.
let mediaProducts: [Target.Dependency] = ["MediaCore", "MediaLog", "PixelBuffers", "VideoCodec", "AudioCodec", "MediaFiles", "MediaPlayback"]
    .map { .product(name: $0, package: "Media") }
// The codecs and scaler under VideoToolboxPrivate, also over FFmpeg. Its libraries are found on
// macOS and Linux only: elsewhere, and without the Media package, VideoToolbox has no codecs.
// HIToolbox's Toolbox modules. FRAMEWORKS_SHARED_GRAPHITE takes them from
// Graphite's shared library instead, which the 32-bit QD links too, so that
// both see one QuickDraw.
let toolbox: [Target.Dependency] = Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
    ? [.product(name: "GraphiteToolbox", package: "Graphite")]
    : ["GraphiteCore", "GraphiteEvents", "GraphiteViews", "Graphite2D", "GraphiteAppearance", "GraphiteMenus", "GraphiteText", "GraphiteWindows", "GraphiteControls", "GraphiteDialogs", "GraphiteLists", "GraphiteScrap"]
        .map { .product(name: $0, package: "Graphite") }
// CarbonCore's Resource Manager is GraphiteResources'; off Apple platforms
// FRAMEWORKS_SHARED_GRAPHITE takes it from Graphite's shared library, as for
// HIToolbox.
let carbonCore: [Target.Dependency] = Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
    ? [.product(name: "GraphiteToolbox", package: "Graphite")]
    : ["GraphiteCore", "GraphiteFiles", "GraphiteResources", "GraphiteTasks"].map { .product(name: $0, package: "Graphite") }
let videoEngine: [Target.Dependency] = Context.environment["FRAMEWORKS_WITHOUT_QTKIT"] != nil ? [] :
    ["MediaCore", "PixelBuffers", "VideoCodec"].map { .product(name: $0, package: "Media", condition: .when(platforms: [.macOS, .linux])) }

// Where Scripts/fetch-swift-crypto.sh put swift-crypto, for a build or a test of SecurityPrivate on Apple platforms.
let patchedCrypto = Context.environment["FRAMEWORKS_SWIFT_CRYPTO"]

#if canImport(Darwin)
let frameworks = [
    Framework(name: "QuartzCore", hasPrivate: true, hasConstants: true),
    Framework(name: "HIToolbox", hasPrivate: true, privateDependencies: toolbox, privateIsDynamic: true, objcPlatforms: [.macOS]),
    Framework(name: "CarbonCore", hasPrivate: true, privateDependencies: carbonCore, privateIsDynamic: true, hasNativeInterface: false),
    // The classes AppKit and UIKit share, in one framework under both.
    Framework(name: "UIFoundation"),
    Framework(name: "CollectionViewCore"),
    Framework(name: "CoreAutoLayout"),
    Framework(name: "AppKit", dependencies: ["QuartzCore", "CoreMIDI", "CoreData", "UIFoundation", "CollectionViewCore", "CoreAutoLayout"], hasPrivate: true, usesPlatform: true, objcPlatforms: [.macOS]),
    Framework(name: "UIKit", dependencies: ["QuartzCore", "UIFoundation", "CollectionViewCore", "CoreAutoLayout"], hasPrivate: true, privateDependencies: [.product(name: "CacaoScrollPhysics", package: "Cacao"), .product(name: "CacaoSymbols", package: "Cacao")], privateIsDynamic: true, objcPlatforms: [.iOS, .macCatalyst]),
    Framework(name: "CoreWLAN", hasPrivate: true, usesPlatform: true, hasConstants: true),
    Framework(name: "PushKit", hasPrivate: true, hasConstants: true),
    Framework(name: "BackgroundTasks", hasPrivate: true, hasConstants: true, objcPlatforms: [.iOS, .macCatalyst]),
    Framework(name: "CoreBluetooth", hasPrivate: true, privateDependencies: [.product(name: "Bluetooth", package: "Bluetooth")], privateIsDynamic: true, usesPlatform: true, hasConstants: true),
    Framework(name: "CoreMIDI", hasPrivate: true, usesPlatform: true, hasConstants: true),
    Framework(name: "MobileWiFi", hasPrivate: true, usesPlatform: true),
    Framework(name: "MobileDevice", hasPrivate: true, privateDependencies: [libimobiledevice], objcPlatforms: [.macOS]),
    Framework(name: "QTKit", hasPrivate: true, privateDependencies: mediaProducts, privateIsDynamic: true, hasConstants: true, objcPlatforms: [.macOS]),
    Framework(name: "DeviceCheck", hasPrivate: true, hasConstants: true),
    Framework(name: "CoreTelephony", hasPrivate: true, hasConstants: true),
    Framework(name: "WatchConnectivity", hasPrivate: true, hasConstants: true, objcPlatforms: [.iOS, .macCatalyst]),
    Framework(name: "CarPlay", dependencies: ["UIKit"], hasConstants: true, objcPlatforms: [.iOS, .macCatalyst]),
    Framework(name: "MetricKit", hasPrivate: true),
    // CryptoKit, PassKit and CryptoTokenKit import it.
    Framework(name: "LocalAuthentication", hasPrivate: true, hasConstants: true, importedBySDKModules: true),
    Framework(name: "CoreData", hasPrivate: true, privateDependencies: [.product(name: "CoreModel", package: "CoreModel"), .product(name: "CoreModelSQLite", package: "CoreModel-SQLite")], privateIsDynamic: true, hasConstants: true),
    Framework(name: "VideoToolbox", hasPrivate: true, privateDependencies: videoEngine, privateIsDynamic: true, hasConstants: true, importedBySDKModules: true),
    Framework(name: "SpriteKit", hasPrivate: true, privateDependencies: [.product(name: "SpriteCore", package: "swift-sprite"), .product(name: "SpriteGraph", package: "swift-sprite"), .product(name: "SpritePhysics", package: "swift-sprite"), .product(name: "SpriteScene", package: "swift-sprite"), .product(name: "SpriteFormats", package: "swift-sprite")], privateIsDynamic: true, hasConstants: true),
]
let packageDependencies: [Package.Dependency] = [
    .package(url: "https://github.com/TunkiOS/Platform.git", from: "0.2.0"),
]
#else
// QuartzCorePrivate's portable subset is declared below.
let frameworks = [
    Framework(name: "CoreWLAN", hasPrivate: true),
    Framework(name: "HIToolbox", hasPrivate: true, privateDependencies: toolbox, privateIsDynamic: true, hasPortableNativeInterface: true),
    Framework(name: "CarbonCore", hasPrivate: true, privateDependencies: carbonCore, privateIsDynamic: true, hasNativeInterface: false, hasPortableExports: true),
    Framework(name: "QTKit", hasPrivate: true, privateDependencies: mediaProducts, privateIsDynamic: true),
    Framework(name: "DeviceCheck", hasPrivate: true, hasConstants: true),
    Framework(name: "CoreTelephony", hasPrivate: true, hasConstants: true),
    Framework(name: "WatchConnectivity", hasPrivate: true, hasConstants: true, objcPlatforms: [.iOS, .macCatalyst]),
    Framework(name: "CarPlay", dependencies: ["UIKit"], hasConstants: true, objcPlatforms: [.iOS, .macCatalyst]),
    Framework(name: "MetricKit", hasPrivate: true),
    Framework(name: "LocalAuthentication", hasPrivate: true, hasConstants: true),
    Framework(name: "CoreData", hasPrivate: true, privateDependencies: [.product(name: "CoreModel", package: "CoreModel"), .product(name: "CoreModelSQLite", package: "CoreModel-SQLite")], privateIsDynamic: true, hasConstants: true),
    Framework(name: "PushKit", hasPrivate: true),
    Framework(name: "BackgroundTasks", hasPrivate: true),
    Framework(name: "CoreBluetooth", hasPrivate: true, privateDependencies: [.product(name: "Bluetooth", package: "Bluetooth")], privateIsDynamic: true),
    Framework(name: "UIKit", hasPrivate: true, privateDependencies: [.product(name: "CacaoScrollPhysics", package: "Cacao"), .product(name: "CacaoSymbols", package: "Cacao")], privateIsDynamic: true),
    Framework(name: "CoreMIDI", hasPrivate: true),
    Framework(name: "MobileWiFi", hasPrivate: true),
    Framework(name: "MobileDevice", hasPrivate: true, privateDependencies: [libimobiledevice]),
    Framework(name: "VideoToolbox", hasPrivate: true, privateDependencies: videoEngine, privateIsDynamic: true),
    Framework(name: "SpriteKit", hasPrivate: true, privateDependencies: [.product(name: "SpriteCore", package: "swift-sprite"), .product(name: "SpriteGraph", package: "swift-sprite"), .product(name: "SpritePhysics", package: "swift-sprite"), .product(name: "SpriteScene", package: "swift-sprite"), .product(name: "SpriteFormats", package: "swift-sprite")], privateIsDynamic: true),
]
let packageDependencies: [Package.Dependency] = []
#endif

#if canImport(Darwin)
/// Targets here are named after the SDK's modules (AppKit, QuartzCore, CoreMIDI, and so on),
/// and the build puts every one of them on the module search path of every target. A target
/// that imports the SDK's module of the same name, directly or through another SDK module,
/// would then read this package's module, whose header modules it cannot resolve. These flags
/// search the SDK's own Swift modules first, for the targets that are built against the SDK.
///
/// - Parameter frameworks: SDK frameworks that keep their Swift module in the framework itself
///   (the rest are in the SDK's `usr/lib/swift`, which is always searched).
func sdkModuleFlags(frameworks sdkFrameworks: [String] = ["AppKit", "CoreData"]) -> [SwiftSetting] {
    guard let sdk = Context.environment["SDKROOT"] else { return [] }
    let directories = ["\(sdk)/usr/lib/swift"] + sdkFrameworks.map { "\(sdk)/System/Library/Frameworks/\($0).framework/Modules" }
    let existing = directories.filter { FileManager.default.fileExists(atPath: $0) }
    return [.unsafeFlags(existing.flatMap { ["-I", $0] })]
}

/// An SDK module a framework's Swift target imports may itself import another framework this
/// package also builds, as CryptoKit imports LocalAuthentication. Unless the target depends on
/// that framework, the package's module is found by name but its header module is not on the
/// target's search path. These flags search the SDK's Swift module first for each framework
/// marked `importedBySDKModules` that the target does not depend on. Only that framework's own
/// module directory is added: the SDK's `usr/lib/swift` also holds the Swift modules of
/// frameworks the target does depend on. `SDKROOT` is the Mac's SDK whatever the build is for, so
/// a build for another platform names its SDK in `FRAMEWORKS_SDK`.
func sdkFrameworkModuleFlags(for framework: Framework) -> [SwiftSetting] {
    guard let sdk = Context.environment["FRAMEWORKS_SDK"] ?? Context.environment["SDKROOT"] else { return [] }
    let directories = frameworks
        .filter { $0.importedBySDKModules && $0.name != framework.name && !framework.dependencies.contains($0.name) }
        .map { "\(sdk)/System/Library/Frameworks/\($0.name).framework/Modules" }
        .filter { FileManager.default.fileExists(atPath: $0) }
    return directories.isEmpty ? [] : [.unsafeFlags(directories.flatMap { ["-I", $0] })]
}
#else
func sdkModuleFlags(frameworks: [String] = []) -> [SwiftSetting] { [] }
func sdkFrameworkModuleFlags(for framework: Framework) -> [SwiftSetting] { [] }
#endif

/// The names of what is in a directory; none if there is no such directory.
///
/// FileManager's list is not used: on macOS it also asks about the volume, from a system service whose
/// answer at times never comes in the sandbox this file runs in, and then the build waits forever.
func names(in directory: String) -> [String] {
    guard let stream = opendir(directory) else { return [] }
    defer { closedir(stream) }
    var names: [String] = []
    while let entry = readdir(stream) {
        let name = withUnsafePointer(to: &entry.pointee.d_name) {
            $0.withMemoryRebound(to: CChar.self, capacity: MemoryLayout.size(ofValue: $0.pointee)) { String(cString: $0) }
        }
        if name != ".", name != ".." { names.append(name) }
    }
    return names
}

/// The C and Objective-C files directly inside a framework's source directory. Off
/// Apple platforms, where there is no Objective-C runtime, the C files only.
func objectiveCSources(in directory: String) -> [String] {
    let root = Context.packageDirectory + "/" + directory
    let files = names(in: root)
    #if canImport(Darwin)
    return files.filter { $0.hasSuffix(".m") || $0.hasSuffix(".c") }.sorted()
    #else
    return files.filter { $0.hasSuffix(".c") }.sorted()
    #endif
}

/// Every C and Objective-C file directly inside a framework's source directory, which
/// its Swift target leaves to the Clang target.
func clangFiles(in directory: String) -> [String] {
    let root = Context.packageDirectory + "/" + directory
    let files = names(in: root)
    return files.filter { $0.hasSuffix(".m") || $0.hasSuffix(".c") }.sorted()
}

#if canImport(Darwin)
/// What the package's Swift target of a framework leaves out: `Overlay` holds the
/// SDK's Swift API for the standalone framework, which extends the framework's own
/// classes in one module and so cannot build over the separate headers module here.
func packageOnlyExclusions(in directory: String) -> [String] {
    FileManager.default.fileExists(atPath: Context.packageDirectory + "/" + directory + "/Overlay") ? ["Overlay"] : []
}
#else
func packageOnlyExclusions(in directory: String) -> [String] { [] }

/// The directory holding Core Foundation's headers, which the Swift toolchain
/// ships beside its runtime (`<toolchain>/usr/lib/swift`) off Apple platforms.
/// C targets need it on their search path; the Swift compiler finds it itself.
func coreFoundationHeaderFlags() -> [CSetting] {
    let path = ProcessInfo.processInfo.environment["PATH"] ?? ""
    for directory in path.split(separator: ":") {
        let candidate = URL(fileURLWithPath: String(directory)).deletingLastPathComponent()
            .appendingPathComponent("lib/swift").path
        if FileManager.default.fileExists(atPath: candidate + "/CoreFoundation/CoreFoundation.h") {
            return [.unsafeFlags(["-I", candidate])]
        }
    }
    return []
}
#endif

var products: [Product] = [
    .library(name: "FoundationPrivate", targets: ["FoundationPrivate"]),
    .library(name: "CoreGraphicsPrivate", type: .dynamic, targets: ["CoreGraphicsPrivate"]),
] + (withoutCoreText ? [] : [
    .library(name: "CoreTextPrivate", type: .dynamic, targets: ["CoreTextPrivate"]),
])
var targets: [Target] = [
    .target(name: "CoreGraphicsPrivate", dependencies: [
        .product(name: "Silica", package: "Silica"),
        .product(name: "SilicaOnyx2D", package: "Silica"),
        .product(name: "SwiftTextFont", package: "swift-text"),
        .product(name: "JPEG", package: "swift-jpeg"),
    ], path: "Frameworks/CoreGraphics/Private/Sources/CoreGraphicsPrivate"),
    .testTarget(name: "CoreGraphicsPrivateTests", dependencies: ["CoreGraphicsPrivate"],
                path: "Frameworks/CoreGraphics/Private/Tests/CoreGraphicsPrivateTests"),
    .target(name: "FoundationPrivate", path: "Frameworks/Foundation/Private/Sources/FoundationPrivate"),
    .testTarget(name: "FoundationPrivateTests", dependencies: ["FoundationPrivate"],
                path: "Frameworks/Foundation/Private/Tests/FoundationPrivateTests"),
]
// Core Text's logic. The framework itself is built by Scripts/build-implemented-framework.sh:
// a target named CoreText here would hide the SDK's module from every other target.
if !withoutCoreText {
    targets += [
        .target(name: "CoreTextPrivate", dependencies: [
            .product(name: "SwiftText", package: "swift-text"),
            .product(name: "SwiftTextCatalog", package: "swift-text"),
            .product(name: "SwiftTextFont", package: "swift-text"),
        ], path: "Frameworks/CoreText/Private/Sources/CoreTextPrivate",
           // The ICU that comes with Swift, which finds words in Thai, Lao, Burmese and Khmer.
           linkerSettings: [.linkedLibrary("_FoundationICU", .when(platforms: [.linux]))]),
        .testTarget(name: "CoreTextPrivateTests", dependencies: ["CoreTextPrivate"],
                    path: "Frameworks/CoreText/Private/Tests/CoreTextPrivateTests"),
    ]
}
// Frameworks whose names SDK modules import, so a target of that name here would hide the SDK's module, as
// CoreText's would. Only their logic is in the package; Scripts/build-implemented-framework.sh builds the rest.
// Each says so with a BuildsAlone file beside its Sources, or a BuildsForCatalyst file if macOS doesn't have it.
// One that has a PackageBuild file too has its targets below.
let frameworksDirectory = Context.packageDirectory + "/Frameworks"
for name in names(in: frameworksDirectory).sorted() {
    let folder = frameworksDirectory + "/" + name
    // Some have no logic of their own, and so no private module.
    guard FileManager.default.fileExists(atPath: folder + "/BuildsAlone") || FileManager.default.fileExists(atPath: folder + "/BuildsForCatalyst"),
          FileManager.default.fileExists(atPath: folder + "/Private"),
          !FileManager.default.fileExists(atPath: folder + "/Private/PackageBuild") else { continue }
    let directory = "Frameworks/\(name)/Private"
    products.append(.library(name: "\(name)Private", targets: ["\(name)Private"]))
    targets += [
        .target(name: "\(name)Private", path: "\(directory)/Sources/\(name)Private"),
        .testTarget(name: "\(name)PrivateTests", dependencies: [.target(name: "\(name)Private")],
                    path: "\(directory)/Tests/\(name)PrivateTests"),
    ]
}
// Security's logic, over the cryptography of swift-crypto. It is a dynamic library, which the framework links.
// On Apple platforms swift-crypto as it is published gives its work to CryptoKit, which is over Security, so it is
// only here with the patched copy.
#if canImport(Darwin)
let hasSecurity = patchedCrypto != nil
#else
let hasSecurity = true
#endif
if hasSecurity {
    products.append(.library(name: "SecurityPrivate", type: .dynamic, targets: ["SecurityPrivate"]))
    targets += [
        .target(name: "SecurityPrivate", dependencies: [
            .product(name: "Crypto", package: "swift-crypto"),
            .product(name: "CryptoExtras", package: "swift-crypto"),
        ], path: "Frameworks/Security/Private/Sources/SecurityPrivate"),
        .testTarget(name: "SecurityPrivateTests", dependencies: ["SecurityPrivate"],
                    path: "Frameworks/Security/Private/Tests/SecurityPrivateTests"),
    ]
}
// Image I/O's logic, over the JPEG codec. It is a dynamic library, which the framework links.
products.append(.library(name: "ImageIOPrivate", type: .dynamic, targets: ["ImageIOPrivate"]))
targets += [
    .target(name: "ImageIOPrivate", dependencies: [.product(name: "JPEG", package: "swift-jpeg")],
            path: "Frameworks/ImageIO/Private/Sources/ImageIOPrivate"),
    .testTarget(name: "ImageIOPrivateTests", dependencies: ["ImageIOPrivate"], path: "Frameworks/ImageIO/Private/Tests/ImageIOPrivateTests"),
]
// Model I/O's logic, over the 3D engine. It is a dynamic library, which the framework links.
products.append(.library(name: "ModelIOPrivate", type: .dynamic, targets: ["ModelIOPrivate"]))
targets += [
    .target(name: "ModelIOPrivate", dependencies: [
        .product(name: "SceneCore", package: "swift-scene"),
        .product(name: "SceneModel", package: "swift-scene"),
    ], path: "Frameworks/ModelIO/Private/Sources/ModelIOPrivate"),
    .testTarget(name: "ModelIOPrivateTests", dependencies: ["ModelIOPrivate"],
                path: "Frameworks/ModelIO/Private/Tests/ModelIOPrivateTests"),
]
// SceneKit's logic, over the 3D engine. It is a dynamic library, which the framework links.
products.append(.library(name: "SceneKitPrivate", type: .dynamic, targets: ["SceneKitPrivate"]))
targets += [
    .target(name: "SceneKitPrivate", dependencies: [
        .product(name: "SceneCore", package: "swift-scene"),
        .product(name: "SceneGraph", package: "swift-scene"),
        .product(name: "SceneSCN", package: "swift-scene"),
        .product(name: "SceneSCNPhysics", package: "swift-scene"),
        .product(name: "ScenePhysics", package: "swift-scene"),
        .product(name: "SceneGL", package: "swift-scene"),
        .product(name: "SceneFormats", package: "swift-scene"),
    ], path: "Frameworks/SceneKit/Private/Sources/SceneKitPrivate"),
    .testTarget(name: "SceneKitPrivateTests", dependencies: ["SceneKitPrivate"],
                path: "Frameworks/SceneKit/Private/Tests/SceneKitPrivateTests"),
]
// AVFAudio's logic, over the codecs and file formats of the media engine. It is a dynamic library, which the framework links.
let audioEngine: [Target.Dependency] = Context.environment["FRAMEWORKS_WITHOUT_QTKIT"] != nil ? [] :
    ["MediaCore", "MediaLog", "AudioCodec", "MediaFiles"].map { .product(name: $0, package: "Media", condition: .when(platforms: [.macOS, .linux])) }
products.append(.library(name: "AVFAudioPrivate", type: .dynamic, targets: ["AVFAudioPrivate"]))
targets += [
    .target(name: "AVFAudioPrivate", dependencies: audioEngine, path: "Frameworks/AVFAudio/Private/Sources/AVFAudioPrivate"),
    .testTarget(name: "AVFAudioPrivateTests", dependencies: ["AVFAudioPrivate"], path: "Frameworks/AVFAudio/Private/Tests/AVFAudioPrivateTests"),
]
// AudioToolbox's logic, over the codecs of the media engine. It is a dynamic library, which the framework links.
let toolboxEngine: [Target.Dependency] = Context.environment["FRAMEWORKS_WITHOUT_QTKIT"] != nil ? [] :
    ["MediaCore", "MediaLog", "AudioCodec"].map { .product(name: $0, package: "Media", condition: .when(platforms: [.macOS, .linux])) }
products.append(.library(name: "AudioToolboxPrivate", type: .dynamic, targets: ["AudioToolboxPrivate"]))
targets += [
    .target(name: "AudioToolboxPrivate", dependencies: toolboxEngine, path: "Frameworks/AudioToolbox/Private/Sources/AudioToolboxPrivate"),
    .testTarget(name: "AudioToolboxPrivateTests", dependencies: ["AudioToolboxPrivate"], path: "Frameworks/AudioToolbox/Private/Tests/AudioToolboxPrivateTests"),
]
// AVFoundation's logic, over the media engine's codecs, files and playback. It is a dynamic library, which the framework links.
// Nothing of it works without the engine, which iOS doesn't have here.
if Context.environment["FRAMEWORKS_WITHOUT_QTKIT"] == nil {
    let movieEngine: [Target.Dependency] = ["MediaCore", "MediaLog", "PixelBuffers", "VideoCodec", "AudioCodec", "MediaFiles", "MediaPlayback"]
        .map { .product(name: $0, package: "Media", condition: .when(platforms: [.macOS, .linux])) }
    products.append(.library(name: "AVFoundationPrivate", type: .dynamic, targets: ["AVFoundationPrivate"]))
    targets += [
        .target(name: "AVFoundationPrivate", dependencies: movieEngine, path: "Frameworks/AVFoundation/Private/Sources/AVFoundationPrivate"),
        .testTarget(name: "AVFoundationPrivateTests", dependencies: ["AVFoundationPrivate"], path: "Frameworks/AVFoundation/Private/Tests/AVFoundationPrivateTests"),
    ]
}

// The standalone Foundation library is being developed in dependency order.
// Its Private product can be consumed independently of the complete ABI.

#if !canImport(Darwin)
// Core Graphics' public headers, for the C interfaces built here over them
// (HIToolbox's). Apple platforms have the SDK's.
targets.append(.target(name: "CoreGraphics", path: "Frameworks/CoreGraphics", sources: ["PortableHeaders"],
                       publicHeadersPath: "include", cSettings: coreFoundationHeaderFlags()))
// Core Graphics on Linux puts Core Foundation's objects behind the references of Silica's C library, which has the functions
// (Scripts/build-coregraphics-32.sh, for 32-bit and 64-bit processors). On Apple platforms there is nothing in it.
products.append(.library(name: "CoreGraphics32", type: .dynamic, targets: ["CoreGraphics32"]))
targets.append(.target(name: "CoreGraphics32",
                       dependencies: [.product(name: "SilicaCoreGraphicsABI", package: "Silica")],
                       path: "Frameworks/CoreGraphics/Sources32",
                       exclude: clangFiles(in: "Frameworks/CoreGraphics/Sources32"),
                       swiftSettings: [.swiftLanguageMode(.v5)]))
// HIServices on Linux has HIView's shapes and the Pasteboard Manager, over Graphite's (Scripts/build-hiservices-32.sh, for 32-bit and 64-bit processors). On
// Apple platforms there is nothing in it.
products.append(.library(name: "HIServices32", type: .dynamic, targets: ["HIServices32"]))
targets.append(.target(name: "HIServices32",
                       dependencies: Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
                           ? [.product(name: "GraphiteToolbox", package: "Graphite")]
                           : ["GraphiteCore", "Graphite2D", "GraphiteScrap"].map { .product(name: $0, package: "Graphite") },
                       path: "Frameworks/HIServices/Sources32",
                       exclude: clangFiles(in: "Frameworks/HIServices/Sources32"),
                       swiftSettings: [.swiftLanguageMode(.v5)]))
// The Apple Event Manager on Linux is the framework's own Swift sources over AEPrivate (Scripts/build-ae-32.sh, for 32-bit and
// 64-bit processors). On Apple platforms Scripts/build-implemented-framework.sh builds them, since the SDK has a module of the name.
products.append(.library(name: "AE32", type: .dynamic, targets: ["AE32"]))
targets.append(.target(name: "AE32", dependencies: ["AEPrivate"], path: "Frameworks/AE/Sources",
                       exclude: clangFiles(in: "Frameworks/AE/Sources"), swiftSettings: [.swiftLanguageMode(.v5)]))
// OSServices on Linux has the Power Manager, for the 32-bit processors (Scripts/build-osservices-32.sh). On Apple platforms and
// 64-bit processors there is nothing in it.
products.append(.library(name: "OSServices32", type: .dynamic, targets: ["OSServices32"]))
targets.append(.target(name: "OSServices32", path: "Frameworks/OSServices/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// CarbonSound on Linux has the Sound Manager's channels, over Graphite's, for the 32-bit processors
// (Scripts/build-carbonsound-32.sh). On Apple platforms and 64-bit processors there is nothing in it.
products.append(.library(name: "CarbonSound32", type: .dynamic, targets: ["CarbonSound32"]))
targets.append(.target(name: "CarbonSound32",
                       dependencies: Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
                           ? [.product(name: "GraphiteToolbox", package: "Graphite")]
                           : ["GraphiteCore", "GraphiteSound"].map { .product(name: $0, package: "Graphite") },
                       path: "Frameworks/CarbonSound/Sources32",
                       exclude: clangFiles(in: "Frameworks/CarbonSound/Sources32"),
                       swiftSettings: [.swiftLanguageMode(.v5)]))
// CommonPanels on Linux has the color picker's and the Fonts panel's calls, with font collections over Graphite's, for the 32-bit processors
// (Scripts/build-commonpanels-32.sh). On Apple platforms it is the framework's placeholders.
products.append(.library(name: "CommonPanels32", type: .dynamic, targets: ["CommonPanels32"]))
targets.append(.target(name: "CommonPanels32",
                       dependencies: Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
                           ? [.product(name: "GraphiteToolbox", package: "Graphite")]
                           : ["GraphiteCore", "GraphiteText"].map { .product(name: $0, package: "Graphite") },
                       path: "Frameworks/CommonPanels/Sources32",
                       exclude: clangFiles(in: "Frameworks/CommonPanels/Sources32"), swiftSettings: [.swiftLanguageMode(.v5)]))
// SpeechRecognition on Linux has the Speech Recognition Manager's calls, which all fail, for the 32-bit processors
// (Scripts/build-speechrecognition-32.sh). On Apple platforms it is the framework's placeholders.
products.append(.library(name: "SpeechRecognition32", type: .dynamic, targets: ["SpeechRecognition32"]))
targets.append(.target(name: "SpeechRecognition32", path: "Frameworks/SpeechRecognition/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// OpenScripting on Linux has the Open Scripting Architecture's calls, which all fail, for the 32-bit processors
// (Scripts/build-openscripting-32.sh). On Apple platforms it is the framework's placeholders.
products.append(.library(name: "OpenScripting32", type: .dynamic, targets: ["OpenScripting32"]))
targets.append(.target(name: "OpenScripting32", path: "Frameworks/OpenScripting/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// Help on Linux has Apple Help's calls, with no Help Viewer, for the 32-bit processors (Scripts/build-help-32.sh). On Apple
// platforms it is the framework's placeholders.
products.append(.library(name: "Help32", type: .dynamic, targets: ["Help32"]))
targets.append(.target(name: "Help32", path: "Frameworks/Help/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// Ink on Linux has Ink Services' calls, with no recognizer, for the 32-bit processors (Scripts/build-ink-32.sh). On Apple
// platforms and 64-bit processors there is nothing in it.
products.append(.library(name: "Ink32", type: .dynamic, targets: ["Ink32"]))
targets.append(.target(name: "Ink32", path: "Frameworks/Ink/Sources32", exclude: clangFiles(in: "Frameworks/Ink/Sources32"),
                       swiftSettings: [.swiftLanguageMode(.v5)]))
// HTMLRendering on Linux has the HTML Rendering Library's calls, with no renderer, for the 32-bit processors
// (Scripts/build-htmlrendering-32.sh). On Apple platforms and 64-bit processors there is nothing in it.
products.append(.library(name: "HTMLRendering32", type: .dynamic, targets: ["HTMLRendering32"]))
targets.append(.target(name: "HTMLRendering32", path: "Frameworks/HTMLRendering/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// ImageCapture on Linux has Image Capture's calls, with no service to reach a device through, for the 32-bit processors
// (Scripts/build-imagecapture-32.sh). On Apple platforms it is the framework's placeholders.
products.append(.library(name: "ImageCapture32", type: .dynamic, targets: ["ImageCapture32"]))
targets.append(.target(name: "ImageCapture32", path: "Frameworks/ImageCapture/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// SecurityHI on Linux has the URL Access Manager's calls and the Keychain Manager's that it holds, with neither there, for the
// 32-bit processors (Scripts/build-securityhi-32.sh). On Apple platforms it is the framework's placeholders.
products.append(.library(name: "SecurityHI32", type: .dynamic, targets: ["SecurityHI32"]))
targets.append(.target(name: "SecurityHI32", path: "Frameworks/SecurityHI/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// LaunchServices on Linux has where a file name's extension starts, an OSType's string and what an item is shown as, over Graphite's rules, and the searches
// for an application, with no database of them, for the 32-bit processors (Scripts/build-launchservices-32.sh). On Apple platforms it is the framework's
// placeholders.
products.append(.library(name: "LaunchServices32", type: .dynamic, targets: ["LaunchServices32"]))
targets.append(.target(name: "LaunchServices32",
                       dependencies: Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
                           ? [.product(name: "GraphiteToolbox", package: "Graphite")]
                           : ["GraphiteCore", "GraphiteFiles"].map { .product(name: $0, package: "Graphite") },
                       path: "Frameworks/LaunchServices/Sources32",
                       exclude: clangFiles(in: "Frameworks/LaunchServices/Sources32"), swiftSettings: [.swiftLanguageMode(.v5)]))
// PrintCore on Linux is the framework's own Swift sources over PrintCorePrivate, for the 32-bit processors
// (Scripts/build-printcore-32.sh). On Apple platforms Scripts/build-implemented-framework.sh builds them.
products.append(.library(name: "PrintCore32", type: .dynamic, targets: ["PrintCore32"]))
targets.append(.target(name: "PrintCore32", dependencies: ["PrintCorePrivate"], path: "Frameworks/PrintCore/Sources",
                       swiftSettings: [.swiftLanguageMode(.v5)]))
// Print, a Linux library for the 32-bit processors only, has Carbon's printing dialogs and print loop, over PrintCore's
// sessions, which it reaches by their C names (Scripts/build-print-32.sh).
products.append(.library(name: "Print32", type: .dynamic, targets: ["Print32"]))
targets.append(.target(name: "Print32", path: "Frameworks/Print/Sources32", swiftSettings: [.swiftLanguageMode(.v5)]))
// NavigationServices, a Linux library for the 32-bit processors only, has Navigation Services' calls: the alerts and
// the file dialogs, over Graphite's (Scripts/build-navigationservices-32.sh).
products.append(.library(name: "NavigationServices32", type: .dynamic, targets: ["NavigationServices32"]))
targets.append(.target(name: "NavigationServices32",
                       dependencies: Context.environment["FRAMEWORKS_SHARED_GRAPHITE"] != nil
                           ? [.product(name: "GraphiteToolbox", package: "Graphite")]
                           : ["GraphiteCore", "GraphiteDialogs", "GraphiteFiles", "GraphiteNavigation"]
                               .map { .product(name: $0, package: "Graphite") },
                       path: "Frameworks/NavigationServices/Sources32",
                       exclude: clangFiles(in: "Frameworks/NavigationServices/Sources32"),
                       swiftSettings: [.swiftLanguageMode(.v5)]))
products.append(.library(name: "QuartzCorePrivate", targets: ["QuartzCorePrivate"]))
// Use the same Swift implementation and test sources as the native framework.
// Core Graphics and Core Text dependent layer state is available on Darwin.
targets.append(.target(name: "QuartzCorePrivate",
                       path: "Frameworks/QuartzCore/Private/Sources/QuartzCorePrivate/Portable",
                       swiftSettings: [.swiftLanguageMode(.v5)]))
targets.append(.testTarget(name: "QuartzCorePrivateTests", dependencies: ["QuartzCorePrivate"],
                           path: "Frameworks/QuartzCore/Private/Tests/QuartzCorePrivateTests/Portable"))
products.append(.library(name: "AppKitPrivate", targets: ["AppKitPrivate"]))
targets.append(.target(name: "AppKitPrivate", path: "Frameworks/AppKit/Private/Sources/AppKitPrivate",
                       swiftSettings: [.swiftLanguageMode(.v5)]))
targets.append(.testTarget(name: "AppKitPrivateTests", dependencies: ["AppKitPrivate"],
                           path: "Frameworks/AppKit/Private/Tests/AppKitPrivateTests",
                           swiftSettings: [.swiftLanguageMode(.v5)]))
#endif

// Graphite, under HIToolbox, declares a lower iOS version than its own
// dependencies need, which SwiftPM's native build system rejects for any iOS
// or Catalyst destination. HIToolbox is macOS only, so builds for those
// destinations leave both out.
let withoutHIToolbox = Context.environment["FRAMEWORKS_WITHOUT_HITOOLBOX"] != nil

// QTKit is a macOS framework, so builds for iOS and Catalyst destinations leave it out, and
// its engine with it.
let withoutQTKit = Context.environment["FRAMEWORKS_WITHOUT_QTKIT"] != nil

for framework in frameworks where !(withoutHIToolbox && ["HIToolbox", "CarbonCore"].contains(framework.name)) && !(withoutMobileDevice && framework.name == "MobileDevice") && !(withoutQTKit && framework.name == "QTKit") {
    let name = framework.name
    let directory = "Frameworks/\(name)"
    var umbrellaDependencies: [Target.Dependency] = []
    var umbrellaSettings: [SwiftSetting] = []

    if framework.hasPrivate {
        // QTKitPrivate plays sound through the SDK's AudioToolbox, whose Swift module imports
        // CoreMIDI: it and its tests must find the SDK's own module before this package's.
        let privateSDKFlags = name == "QTKit" ? sdkModuleFlags(frameworks: []) : []
        products.append(.library(name: "\(name)Private", type: framework.privateIsDynamic ? .dynamic : nil, targets: ["\(name)Private"]))
        targets.append(.target(
            name: "\(name)Private",
            dependencies: framework.privateDependencies,
            path: "\(directory)/Private/Sources/\(name)Private",
            // UIKit's builds in Swift 6 mode; the others stay in Swift 5 mode for now.
            swiftSettings: (name == "UIKit" ? [] : [.swiftLanguageMode(.v5)]) + privateSDKFlags
        ))
        targets.append(.testTarget(
            name: "\(name)PrivateTests",
            dependencies: [.target(name: "\(name)Private")],
            path: "\(directory)/Private/Tests/\(name)PrivateTests",
            swiftSettings: (name == "AppKit" ? [.swiftLanguageMode(.v5)] : []) + privateSDKFlags
        ))
        umbrellaDependencies.append(.target(name: "\(name)Private"))
    }

    #if canImport(Darwin)
    let buildsNativeInterface = framework.hasNativeInterface
    let headerDependencies = framework.dependencies.map { Target.Dependency.target(name: "\($0)Headers") }
    let headerSettings: [CSetting] = []
    #else
    // A C-only interface builds here too, over swift-corelibs-foundation's Core
    // Foundation and this repository's Core Graphics headers.
    let buildsNativeInterface = framework.hasPortableNativeInterface
    let headerDependencies: [Target.Dependency] = [.target(name: "CoreGraphics")]
    let headerSettings = coreFoundationHeaderFlags()
    #endif
    if buildsNativeInterface {
    // A separate Clang target publishes the headers to the implementation and
    // downstream packages. Its suffixed module name avoids collisions with SDK
    // overlays and lets the Swift implementation retain the framework's name.
    // PackageHeaders references the standalone build's original headers.
    // Every C and Objective-C file of the implementation is built here, since
    // SwiftPM does not mix languages in one target; the Swift target leaves them out.
    let clangSources = objectiveCSources(in: "\(directory)/Sources")
    targets.append(.target(
        name: "\(name)Headers",
        dependencies: headerDependencies,
        path: directory,
        sources: clangSources.map { "Sources/\($0)" },
        publicHeadersPath: "PackageHeaders",
        cSettings: headerSettings
    ))

    var dependencies: [Target.Dependency] = [.target(name: "\(name)Headers")]
    if framework.hasPrivate {
        dependencies.append(.target(name: "\(name)Private"))
        // The adapter names the engine's modules directly, as well as through the private module.
        dependencies += framework.privateDependencies
    }
    for other in framework.dependencies {
        dependencies.append(.target(name: other))
    }
    if framework.usesPlatform {
        dependencies.append(.product(name: "CTKP", package: "Platform"))
    }
    targets.append(.target(
        name: name,
        dependencies: dependencies,
        path: "\(directory)/Sources",
        exclude: clangFiles(in: "\(directory)/Sources") + packageOnlyExclusions(in: "\(directory)/Sources"),
        swiftSettings: [.swiftLanguageMode(.v5)] + (["SpriteKit", "QTKit"].contains(name) ? sdkModuleFlags() : []) + sdkFrameworkModuleFlags(for: framework)
    ))
    if framework.hasPortableNativeInterface {
        targets.append(.testTarget(
            name: "\(name)Tests",
            dependencies: [.target(name: name), .target(name: "\(name)Headers")],
            path: "\(directory)/Tests/\(name)Tests"
        ))
    }
    #if canImport(Darwin)
    umbrellaDependencies.append(.target(
        name: name,
        condition: .when(platforms: framework.objcPlatforms, traits: ["ObjC"])
    ))
    umbrellaSettings.append(.define("OBJC", .when(platforms: framework.objcPlatforms, traits: ["ObjC"])))
    #else
    umbrellaDependencies.append(.target(name: name))
    umbrellaSettings.append(.define("NATIVE_INTERFACE"))
    #endif
    }

    #if !canImport(Darwin)
    if framework.hasPortableExports && !buildsNativeInterface {
        targets.append(.target(
            name: name,
            dependencies: [.target(name: "\(name)Private")] + framework.privateDependencies,
            path: "\(directory)/Sources32",
            exclude: clangFiles(in: "\(directory)/Sources32"),
            swiftSettings: [.swiftLanguageMode(.v5)]
        ))
    }
    #endif

    targets.append(.target(
        name: "\(name)Kit",
        dependencies: umbrellaDependencies,
        path: "\(directory)/Kit",
        swiftSettings: umbrellaSettings + (["SpriteKit", "QTKit"].contains(name) ? sdkModuleFlags() : []) + sdkFrameworkModuleFlags(for: framework)
    ))
    products.append(.library(name: name, targets: ["\(name)Kit"]))
}

// libimobiledevice and libplist (which it needs), from pkg-config.
if !withoutMobileDevice {
    targets.append(.systemLibrary(
        name: "CLibimobiledevice",
        path: "Frameworks/MobileDevice/CLibimobiledevice",
        pkgConfig: "libimobiledevice-1.0",
        providers: [.brew(["libimobiledevice"]), .apt(["libimobiledevice-dev"])]
    ))
}

#if canImport(Darwin)
// SpriteView is a separate framework in the SDK (a cross-import overlay of SpriteKit and SwiftUI).
targets.append(.target(
    name: "_SpriteKit_SwiftUI",
    dependencies: [.target(name: "SpriteKit")],
    path: "Frameworks/_SpriteKit_SwiftUI/Sources",
    swiftSettings: [.swiftLanguageMode(.v5)] + sdkModuleFlags()
))
products.append(.library(name: "_SpriteKit_SwiftUI", targets: ["_SpriteKit_SwiftUI"]))
#endif

let package = Package(
    name: "Frameworks",
    platforms: [.macOS(.v15), .iOS(.v18), .tvOS(.v18), .watchOS(.v11)],
    products: products,
    traits: [
        .trait(name: "ObjC", description: "Build the Objective-C frameworks on supported Apple platforms."),
        .default(enabledTraits: ["ObjC"]),
    ],
    dependencies: packageDependencies + [
        // The 2D engine SpriteKitPrivate builds on.
        .package(url: "https://github.com/PureSwift/swift-sprite.git", branch: "master"),
        // The 3D engine that ModelIOPrivate and SceneKitPrivate build on, without its SDL parts.
        .package(url: "https://github.com/PureSwift/swift-scene.git", branch: "master", traits: []),
        .package(url: "https://github.com/PureSwift/Bluetooth.git", from: "8.2.2", traits: ["DisableCoreBluetoothInterop"]),
        .package(url: "https://github.com/PureSwift/Silica.git", from: "3.4.0"),
        .package(url: "https://github.com/PureSwift/swift-jpeg.git", from: "0.1.1"),
        // The cryptography under SecurityPrivate. The framework is built with a patched copy: see Scripts/fetch-swift-crypto.sh.
        patchedCrypto.map { .package(name: "swift-crypto", path: $0) } ?? .package(url: "https://github.com/apple/swift-crypto.git", exact: "4.5.2"),
        // The object graph and SQLite store CoreDataPrivate builds on.
        .package(url: "https://github.com/PureSwift/CoreModel.git", from: "2.11.0"),
        .package(url: "https://github.com/PureSwift/CoreModel-SQLite.git", from: "0.3.3"),
        // Scrolling physics (velocity, deceleration, rubber band, spring-back) and system symbols'
        // drawings under UIKitPrivate.
        .package(url: "https://github.com/PureSwift/Cacao.git", from: "0.8.3"),
        // Reads font files under CoreGraphicsPrivate; and shapes text, breaks it into lines and sets it in frames under
        // CoreTextPrivate, for which it needs the libraries that its default traits stand for.
        .package(url: "https://github.com/PureSwift/swift-text.git", from: "0.1.18", traits: withoutCoreText ? [] : [.defaults]),
    ] + (withoutHIToolbox ? [] : [
        .package(url: "https://github.com/PureSwift/Graphite.git", from: "0.1.85", traits: []),
    ] as [Package.Dependency]) + (withoutQTKit ? [] : [
        // Reads, edits, plays and writes QTKit's movies, and codes VideoToolbox's pictures.
        .package(url: "https://github.com/PureSwift/Media.git", from: "0.1.3"),
    ] as [Package.Dependency]),
    targets: targets
)
