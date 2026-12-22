# frameworks
Tunki OS Darwin Frameworks

Objective-C frameworks implemented in Swift, Swift overlays for Apple's
frameworks, and Swift-only frameworks, built for the Darwin ABI.

- `Overlays/` holds the Swift overlays: each directory is one module,
  compiled over the SDK's headers into a `libswift<Module>.dylib` that
  programs built against Apple's SDKs bind to.
- `Frameworks/` holds the frameworks this project implements itself, with
  their own Objective-C headers (`include/<Name>`) and Swift implementation
  (`Sources`). A framework's `Private` folder holds the Swift module with its
  logic and that module's tests.
- `Package.swift` declares one library product per supported framework. Each
  product is imported as `<Name>Kit` and reexports the Private module (where
  present), the Objective-C headers, and the Swift implementation. The
  `ObjC` trait, on by default, includes the Objective-C interface on macOS,
  iOS, and Mac Catalyst (AppKit and QTKit are macOS only). Disable it when consuming a
  product to use its Private module alone.
- On a Linux host, the package exposes `CoreWLAN` with its portable Private
  module and no external dependencies. QuartzCorePrivate requires CoreGraphics
  and CoreText and is available on Darwin.

```bash
swift build --product CoreWLAN                           # both, on a Mac
swift build --product CoreWLAN --disable-default-traits  # the Private module alone
swift test --filter CoreWLANPrivateTests
```

An external Swift package can add the `UIKit` product normally and import
`UIKitKit`. `CoreWLANKit` also works with the `ObjC` trait disabled, including
on Linux. Framework header targets use the module maps in `PackageHeaders/`,
which reference the same headers used by the standalone framework builds.

## Building

On a Mac with Xcode 27:

```bash
Scripts/build-overlay.sh os .build/swift-runtime
```

`OVERLAY_TARGET` chooses the target, and with it the SDK. CI builds
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0`
(the default) and `x86_64-apple-ios18.0-simulator`. armv7 iOS needs a Swift
standard library and link stubs Xcode 27 no longer has.

`Scripts/check-overlay.sh` lists the symbols a reference overlay or SDK
stub exports that a built one lacks.
