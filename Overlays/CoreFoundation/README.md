# CoreFoundation

The Swift overlay of Core Foundation: `CGFloat` (the platform-sized
floating-point type, with its numeric, floating-point, hashing, coding and
C-variadic conformances and the conversions to the standard library's
numbers) and `_CFObject` (the protocol that gives Core Foundation's
imported types equality and hashing through `CFEqual` and `CFHash`). Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own. Nearly every `CGFloat` member forwards to the `Double` (or
`Float`) it stores, so those bodies are one-line delegations.

It is compiled as the module `CoreFoundation` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreFoundation <output directory>

which writes `libswiftCoreFoundation.dylib`, installed as
`/usr/lib/swift/libswiftCoreFoundation.dylib`. It builds for
x86_64 and arm64 macOS and for iOS and the x86_64 iOS simulator.

`CGFloat` keeps CoreGraphics' names (`@_originallyDefinedIn`), as the
SDK's does, so programs built against an older SDK, which look for it in
`libswiftCoreGraphics`, and newer ones, which look here, find the same
type. A CoreGraphics overlay should therefore not define its own `CGFloat`.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftCoreFoundation.tbd`. On x86_64 nothing is missing. On arm64 one
symbol is: `CGFloat.init(_:)` taking a `Float80`, a type that exists only
on x86.
