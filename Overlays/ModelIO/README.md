# ModelIO

The Swift overlay of the `ModelIO` module: the values of
`MDLMatrix4x4Array` and of the animated values (`MDLAnimatedScalar`,
`MDLAnimatedVector2`, `MDLAnimatedVector3`, `MDLAnimatedVector4`,
`MDLAnimatedMatrix4x4`, `MDLAnimatedQuaternion`, and the scalar, vector and
quaternion arrays) as Swift arrays, over the Objective-C methods that take
a buffer and a count. Its declarations are the module's public API and
binary interface, which programs built against the SDK link to; the code
behind them is this project's own, written from the public API.

It is compiled as the module `ModelIO` over the SDK's Objective-C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh ModelIO <output directory>

which writes `libswiftModelIO.dylib`, installed as
`/usr/lib/swift/libswiftModelIO.dylib`. It builds for macOS (x86_64 and
arm64), iOS, and the iOS simulator.

The `reset(...:atTimes:)` methods of single animated values require as many
values as times, as the Objective-C methods take one count for both.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftModelIO.tbd`: nothing is missing.
