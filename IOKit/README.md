# IOKit

The Swift overlay of the `IOKit` module: the `kIOReturn…` error codes,
which the C header builds with the `iokit_common_err()` macro that Swift
does not import, so the overlay provides each one as a public variable.
Their declarations are the module's public API and binary interface, which
programs built against the SDK link to; the values follow the documented
layout of a Mach error (system 0x38, subsystem 0, then the code).

It is compiled as the module `IOKit` over the SDK's C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh IOKit <output directory>

which writes `libswiftIOKit.dylib`, installed as
`/usr/lib/swift/libswiftIOKit.dylib`. `swiftc-flags` makes it
force-loadable (`-autolink-force-load`), so programs built against the SDK
can reference `__swift_FORCE_LOAD_$_swiftIOKit`.

Platforms: macOS only (x86_64 and arm64). The iOS SDK's IOKit has headers
but no Clang module, so `IOReturn` is not visible to Swift there and the
overlay does not build for iOS or the iOS simulator.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftIOKit.tbd`: nothing is missing.
