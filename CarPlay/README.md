# CarPlay

The Swift overlay of the `CarPlay` module: `CPNavigationWaypoint.entryPoints`
and `CPRouteSegment.coordinates`, which present the SDK's pointer-and-count
coordinate lists as Swift arrays. The getters are emitted into the programs
that call them (`@_alwaysEmitIntoClient`), so the library holds only the
properties' descriptors; the interface's convenience initializers are
likewise emitted into callers and need nothing here. The declarations are
fixed by the SDK's `CarPlay.swiftinterface`; the code behind them is this
project's own.

It is compiled as the module `CarPlay` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh CarPlay <output directory>

which writes `libswiftCarPlay.dylib`. `swiftc-flags` gives it the
`_swift_FORCE_LOAD_$_swiftCarPlay` symbol that programs built against the
overlay reference.

CarPlay exists only in the iOS SDK, so the macOS targets do not build.

`Scripts/check-overlay.sh` finds nothing missing against the SDK's stub.
