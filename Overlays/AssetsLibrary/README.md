# AssetsLibrary

The Swift overlay of the `AssetsLibrary` module: one method on
`ALAssetsLibrary`, `enumerateGroupsWithTypes(_:usingBlock:failureBlock:)`,
which takes the group types as a `UInt32`, as Swift code written for the
early SDKs passed them, and forwards to the imported
`enumerateGroups(withTypes:using:failureBlock:)`. Its declaration is the
module's public API and binary interface; the body is a plain forward.

It is compiled as the module `AssetsLibrary` over the SDK's framework
headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh AssetsLibrary <output directory>

which writes `libswiftAssetsLibrary.dylib`, installed as
`/usr/lib/swift/libswiftAssetsLibrary.dylib`.

AssetsLibrary exists only in the iOS SDKs, so the macOS targets do not
build (the framework's types are not there). The iOS device and simulator
targets build.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftAssetsLibrary.tbd` and finds nothing missing.
