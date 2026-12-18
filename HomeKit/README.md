# HomeKit

The Swift overlay of the `HomeKit` module: the one symbol the library
itself holds, the Swift 4 global
`HMCharacteristicPropertySupportsEventNotification`, a string. The rest of
HomeKit's Swift API is in the framework, where the SDK's
`HomeKit.swiftinterface` declares it.

It is compiled as the module `HomeKit` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh HomeKit <output directory>

which writes `libswiftHomeKit.dylib`, installed as
`/usr/lib/swift/libswiftHomeKit.dylib`.

How it works:

- The Swift global hides the framework's constant of the same name, so it
  reads the constant by its symbol (with `dlsym`), and answers the
  constant's name where the process has none.

Platforms: the global is unavailable on macOS, and the macOS SDK has no
HomeKit headers, so the overlay builds for iOS and the iOS simulator only
(`arm64-apple-ios18.0`, `x86_64-apple-ios18.0-simulator`); the macOS
targets are not built.

`Scripts/check-overlay.sh` against the SDK's `libswiftHomeKit.tbd` reports
3724 missing symbols: the SDK's library exports the framework's whole Swift
API (the Swift-facing accessors, property descriptors and async entry
points of `HMHome`, `HMService`, `HMUser` and the other classes), and this
overlay holds only the one global above.
