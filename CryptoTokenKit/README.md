# CryptoTokenKit

The Swift overlay of the `CryptoTokenKit` module: the Swift forms of
`TKSmartCard`'s APDU transmission (`send(ins:p1:p2:data:le:reply:)` with a
completion handler, a throwing form and an async form) and
`withSession(_:)`. They are written over the Objective-C methods the
framework's header refines for Swift, from the declarations in the SDK's
`CryptoTokenKit.swiftinterface`; the bodies are this project's own.

It is compiled as the module `CryptoTokenKit` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CryptoTokenKit <output directory>

which writes `libswiftCryptoTokenKit.dylib`, installed as
`/usr/lib/swift/libswiftCryptoTokenKit.dylib`. The same script builds it for
`arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`.

How it works:

- The completion-handler `send` passes the optional `le` to the refined
  Objective-C method as an `NSNumber`.
- The synchronous `send` returns the status word and the response data
  together, and `withSession(_:)` begins a session, runs the closure and
  ends the session, rethrowing an error the closure throws as it is.
- The async `send` checks for cancellation, then resumes a continuation from
  the completion-handler form. It is `@backDeployed` in the SDK; here it is
  an ordinary function, so its symbol is exported for clients that call it.

`Scripts/check-overlay.sh` against the SDK's `libswiftCryptoTokenKit.tbd`
(which only re-exports the framework) reports nothing missing.
