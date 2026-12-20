# CoreImage

The Swift overlay of the `CoreImage` module. The module has no Swift API of
its own: the Swift API is the framework's Objective-C one, which the module
re-exports. The library exists for the symbol that programs built against
the SDK force-load, `__swift_FORCE_LOAD_$_swiftCoreImage`, which
`swiftc-flags` makes it export.

It is compiled as the module `CoreImage` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreImage <output directory>

which writes `libswiftCoreImage.dylib`, installed as
`/usr/lib/swift/libswiftCoreImage.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftCoreImage.tbd`: nothing is missing.
