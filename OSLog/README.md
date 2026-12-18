# OSLog

The Swift overlay of the `OSLog` module: `OSLogStore.getEntries(with:at:matching:)`,
which returns a store's entries as a Swift sequence over its Objective-C
enumerator, and `OSLogMessageComponent.Argument`, a message argument's value
by its category. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own.

It is compiled as the module `OSLog` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh OSLog <output directory>

which writes `libswiftOSLog.dylib`, installed as
`/usr/lib/swift/libswiftOSLog.dylib`.

`swiftc-flags` gives it the `_swift_FORCE_LOAD_$_swiftOSLog` symbol that
programs built against the overlay reference. An argument whose data or
string can't be decoded is `.undefined`, as its category says nothing about
it then.

`Scripts/check-overlay.sh` against the macOS SDK's `libswiftOSLog.tbd`,
which lists only the `_swift_FORCE_LOAD_$_swiftOSLog` symbol, reports
twelve names it expects that this build exports under a different mangling:
`getEntries(with:at:matching:)`, `OSLogMessageComponent.argument` and the
`Argument` type's metadata and cases. The declarations follow the SDK's
interface; the mismatch is in how the checker derives its expected names.
