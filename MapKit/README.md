# MapKit

The Swift overlay of the `MapKit` module: `MKCoordinateSpan` bridged to
`NSValue` (so a span can be boxed, stored in Objective-C collections and
unboxed again), plus the thin Swift wrappers over methods the framework
marks as refined for Swift: `MKMultiPoint.locations(at:)` and
`MKGradientPolylineRenderer`'s `locations` and `setColors(_:locations:)`.
Its declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own.

It is compiled as the module `MapKit` over the SDK's Objective-C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh MapKit <output directory>

which writes `libswiftMapKit.dylib`, installed as
`/usr/lib/swift/libswiftMapKit.dylib`. `swiftc-flags` gives it the
`_swift_FORCE_LOAD_$_swiftMapKit` symbol that programs built against the
overlay reference.

MapKit's newer Swift API lives in the framework itself, and the SDK's
`libswiftMapKit.tbd` lists no Swift symbols, so this library carries only
what older programs bind to. The framework's own Swift types
(`PlaceDescriptor`, `MKMapItem.Identifier`, the selection accessory's
styles) are not provided here.

The gradient renderer wrappers use `NSColor` on macOS and `UIColor`
elsewhere. All four targets (x86_64 and arm64 macOS, arm64 iOS, x86_64
iOS simulator) are expected to build.
