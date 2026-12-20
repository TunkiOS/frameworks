# QuartzCore

The Swift overlay of the `QuartzCore` module: `CATransform3D` bridged to
`NSValue` (so it goes in and out of animation values and key paths), and
`CAFrameRateRange`'s initializer, optional preferred rate and equality.
Its declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own, written from the SDK's declarations and public
documentation.

It is compiled as the module `QuartzCore` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh QuartzCore <output directory>

which writes `libswiftQuartzCore.dylib`, installed as
`/usr/lib/swift/libswiftQuartzCore.dylib`. `swiftc-flags` makes it
force-loadable (`-autolink-force-load`).

How it works:

- The C struct keeps 0 for a frame rate range with no preferred rate; the
  overlay shows that as `nil`, and stores `nil` as 0.
- A nil `NSValue` bridges to an all-zero transform, as Objective-C
  messaging nil would give.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftQuartzCore.tbd`. What it still lacks:

- `CACornerRadii.==` and its `Equatable` conformance: `CACornerRadii` is
  in no public header, so there is no type to extend.
