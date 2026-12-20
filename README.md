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
- `Package.swift` declares each framework as one library product, named for
  the framework, with its Private module and its Objective-C interface. The
  `ObjC` trait, on by default, builds the Objective-C interface on Apple
  platforms; without it (`--disable-default-traits`), or on Linux, only the
  Private modules compile.

```bash
swift build --product CoreWLAN                           # both, on a Mac
swift build --product CoreWLAN --disable-default-traits  # the Private module alone
swift test --filter CoreWLANPrivateTests
```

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
