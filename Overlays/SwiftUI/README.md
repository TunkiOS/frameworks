# SwiftUI

SwiftUI.framework built from OpenSwiftUI, with library evolution and
SwiftUI's own ABI names, so apps built against Apple's SwiftUI can bind to
it. It is built on a Mac with Xcode into a Swift runtime directory.

## App platforms

| App | Architectures | SwiftUI backend |
| --- | --- | --- |
| macOS | arm64 and x86_64 | OpenSwiftUI's AppKit hosting and renderer |
| iOS | arm64 | UIKit |
| Mac Catalyst | arm64 and x86_64 | UIKit |

The runtime to load is chosen from the main executable's Mach-O platform.
Installations with platform directories keep SwiftUI under `platforms/ios`,
`platforms/macos` and `platforms/maccatalyst`; Catalyst shares the macOS
standard library and common overlays.

Native macOS uses OpenSwiftUI's `NSHostingView` and `NSHostingController`
with this repository's AppKit provider.

## Sources

OpenSwiftUI itself is fetched at a pinned commit (currently
`6c0ba6bd6e2f613fccb56807a5df07b46b182413`), staged next to the local
packages below, and patched with `OpenSwiftUI.patch`, which holds this
repository's additions: new files under `Sources/OpenSwiftUI/Compat` and a
few edits to existing ones. Every added file states how complete it is in
its header.

The other packages keep their MIT-licensed sources here, each with its own
license file:

- `OpenAttributeGraph`: https://github.com/OpenSwiftUIProject/OpenAttributeGraph at d4d2376.
- `Compute`: https://github.com/OpenSwiftUIProject/Compute at 41ecaef. This is
  the attribute graph the build uses.
- `OpenRenderBox`: https://github.com/OpenSwiftUIProject/OpenRenderBox at 905042e.
- `OpenCoreGraphics`: https://github.com/OpenSwiftUIProject/OpenCoreGraphics at 74786b9.

What these packages use under other licenses is fetched from the same
commits at build time, into paths `.gitignore` lists:

- The Swift corelibs headers (`SwiftCorelibs`), `TargetConditionals.h`,
  `CFRuntime.h`, `SwiftBridging.h` and `CFCGTypes.h` copies, Apache 2.0.
- Swift's runtime headers, which upstream keeps as git submodules.

Swift Numerics, Swift Syntax (for macros), SymbolLocator and
DarwinPrivateFrameworks remain package dependencies.

`Stubs/libswiftDemangle.tbd` lists the exports of Swift's
`libswiftDemangle.dylib` that Compute calls. The iOS SDK does not ship this
library, but the Swift runtime directory does.

## Changes for Apple's ABI

The patch adds `OPENSWIFTUI_AS_SWIFTUI`, which the build sets:

- Protocol descriptors and interposed symbols take the module's ABI name,
  `SwiftUI`.
- Xcode Preview hooks, preview shims and `DeveloperToolsSupport` are left
  out, since the SDK's are Apple's SwiftUI.
- `SceneBuilder` is a struct, as SwiftUI declares it.
- `WindowGroup` has `init(id:title:lazyContent:)`, which SwiftUI's inlinable
  initializers call.

Toolbar content uses the upstream types with a navigation bar renderer.
Canvas and ImageRenderer have UIKit implementations that draw without
Apple's RenderBox.

The build also compiles against a copy of the SDK's UIKit interface without
`import SwiftUICore`, which would otherwise bring in Apple's SwiftUI types
next to these, and against this repository's DeveloperToolsSupport in place
of the SDK's, whose resources' names and bundles SwiftUI reads through its
SPI. `_MapKit_SwiftUI` compiles against this build's modules, so it is
rebuilt after SwiftUI.

Observation is Swift's own, not OpenObservation, so views track the
`@Observable` types of apps built against Apple's SDK. SwiftUI records and
installs tracking through Observation's SPI (`ObservationTracking._AccessList`,
`_installTracking`, `init(_:)`, `changed`), which `libswiftObservation`
exports but the SDK's interface leaves out; the build compiles against a copy
of that interface declaring it. The access list Observation records into is
the thread-specific value of Darwin's reserved key 106, which
`ObservationThreadLocal.swift` reads and writes.

Compare the exported Swift symbols with an app's imports to find what is
still missing:

```sh
dyld_info -imports App.app/App | grep -o '_$s7SwiftUI[^ ]*' | sort -u \
  | comm -23 - <(nm -gU SwiftUI.framework/SwiftUI | awk '{print $3}' | sort -u)
```
