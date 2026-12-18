# CallKit

The Swift overlay of the `CallKit` module. It provides
`CXProviderConfiguration.supportedHandleTypes`, a set of
`CXHandle.HandleType`, over the set of `NSNumber`s the header declares
(which the module's API notes keep from Swift as `__supportedHandleTypes`).
Its declaration is the module's public API and binary interface; the code
behind it is this project's own. A number that names no handle type is left
out of the set when reading.

It is compiled as the module `CallKit` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh CallKit <output directory>

which writes `libswiftCallKit.dylib`, installed as
`/usr/lib/swift/libswiftCallKit.dylib`.

The property is marked `@available(macOS, unavailable)`, as in the SDK's
interface, so on macOS the library builds but exports nothing usable; it is
built for macOS and for iOS, on both architectures and the simulator.

`Scripts/check-overlay.sh` finds nothing missing against the SDK's
`libswiftCallKit.tbd`.
