# DataDetection

The Swift overlay of the `DataDetection` module. The SDK's
`DataDetection.swiftinterface` declares no API of its own, so this overlay
has none either: programs built against the SDK link the library for its
`_swift_FORCE_LOAD_$_swiftDataDetection` symbol (set up by `swiftc-flags`)
and find their Swift API in the framework. Providing that library is all
this module does.

It is compiled as the module `DataDetection` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh DataDetection <output directory>

which writes `libswiftDataDetection.dylib`, installed as
`/usr/lib/swift/libswiftDataDetection.dylib`.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftDataDetection.tbd`; nothing is missing.
