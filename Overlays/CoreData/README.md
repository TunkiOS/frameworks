# CoreData

The Swift overlay of the `CoreData` module: Core Data's error codes as
`CocoaError.Code` values (under their current names, the deprecated ones
ending in `Error`, and `CocoaError`'s capitalized Swift 3 spellings), the
userInfo of its errors as `CocoaError` properties, and fetching and
counting with a fetch request's result type, as the Swift 5.0 overlay
Xcode ships as a file has them. Beside them is newer API: running blocks on
a context's queue from async code (`perform(schedule:_:)`,
`ScheduledTaskType`, `performAndWait` returning the block's result) and the
untyped `fetch(_:)` returning `[Any]`. Its declarations are the module's
public API and binary interface, which programs built against the SDK link
to; the code behind them is this project's own.

Core Data's Swift API has since moved into the framework itself, and the
SDK's `libswiftCoreData.tbd` lists no Swift symbols, so what is here is
what `libswiftCoreData.dylib` must still export. The rest of the
framework's Swift API (store and attribute types, the notifications' Swift
names, the context's notification payloads) is not here.

It is compiled as the module `CoreData` over the SDK's Objective-C
headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreData <output directory>

which writes `libswiftCoreData.dylib`, installed as
`/usr/lib/swift/libswiftCoreData.dylib`. `swiftc-flags` gives it the
`_swift_FORCE_LOAD_$_swiftCoreData` symbol programs built against the
overlay reference.

Targets: `x86_64-apple-macos15.0`, `arm64-apple-macos15.0`,
`arm64-apple-ios18.0` and `x86_64-apple-ios18.0-simulator`.

`Scripts/check-overlay.sh` compares its symbols with the Swift 5.0 overlay
and the SDK's `libswiftCoreData.tbd`. nothing is missing.
