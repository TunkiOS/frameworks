# CoreTransferable

The Swift overlay of the `CoreTransferable` module: the `Transferable` and
`TransferRepresentation` protocols, the `TransferRepresentationBuilder`
result builder, the `Never` conformances, `DataRepresentation` with its
import-only, export-only and two-way initializers, and `Transferable`
conformance for `URL`, which travels as the UTF-8 bytes of its absolute
string and rejects invalid UTF-8 on import. Its declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own.

It is compiled as the module `CoreTransferable` over the SDK's framework:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreTransferable <output directory>

which writes `libswiftCoreTransferable.dylib`, installed as
`/usr/lib/swift/libswiftCoreTransferable.dylib`. It builds for
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0`
and `x86_64-apple-ios18.0-simulator`.

Primitive representations store their conversion closures; their `Never`
body must not be evaluated, a transport reads the closures instead.

`Package.swift` and `Tests/` are a SwiftPM package for running the
representation tests natively on macOS:

    swift test --package-path CoreTransferable

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`CoreTransferable.tbd`. What it still lacks:

- representations: `FileRepresentation`, `CodableRepresentation`,
  `ProxyRepresentation`, `TupleTransferRepresentation`,
  `ConditionalTransferRepresentation` and the `TransferRepresentationVisibility`
  modifiers, with the builder's tuple and conditional entry points;
- `TransferableError` and the resolved-representation types
  (`ResolvedTransferRepresentation` and its inputs, outputs and values)
  that transports use;
- the `Transferable` conformances of `Data`, `String`, `AttributedString`
  and the like, and the `NSItemProvider` bridging;
- the newer import and export convenience APIs.
