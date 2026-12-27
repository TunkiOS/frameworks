# CoreTransferable

The public C and Objective-C interface of CoreTransferable for 64-bit macOS, and part of its Swift API.
Nothing in the C and Objective-C interface has behavior yet: every function and method stops the program
when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).
- 1 constant, with the value the system's library holds (`Sources/PlaceholderData.m`).
- Part of the Swift API (`Sources/Overlay`), described below.

## Swift API

The Swift sources are in `Sources/Overlay` and are compiled into the framework's binary with the
Objective-C ones. They provide the `Transferable` and `TransferRepresentation` protocols, the
`TransferRepresentationBuilder` result builder for up to ten
representations, `TupleTransferRepresentation`, which holds them in their order, the `Never` conformances, `DataRepresentation` with its
import-only, export-only and two-way initializers, and `Transferable` conformance for `URL`, which
travels as the UTF-8 bytes of its absolute string and rejects invalid UTF-8 on import. The declarations
are the module's public API and binary interface, which programs built against the SDK link to; the code
behind them is this project's own.

The Swift sources build for `x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`.

Primitive representations store their conversion closures; their `Never` body must not be evaluated, a
transport reads the closures instead.

`Package.swift` and `Tests/` are a SwiftPM package for running the representation tests natively on
macOS:

    swift test --package-path Frameworks/CoreTransferable

`Scripts/check-overlay.sh`, with the framework's binary
(`<output directory>/CoreTransferable.framework/CoreTransferable`) as its first argument, compares the
Swift symbols with the SDK's `CoreTransferable.tbd`. What the Swift API still lacks:

- representations: `FileRepresentation`, `CodableRepresentation`, `ProxyRepresentation`,
  `ConditionalTransferRepresentation` and the `TransferRepresentationVisibility` modifiers, with the
  builder's conditional entry points;
- `TransferableError` and the resolved-representation types (`ResolvedTransferRepresentation` and its
  inputs, outputs and values) that transports use;
- the `Transferable` conformances of `Data`, `String`, `AttributedString` and the like, and the
  `NSItemProvider` bridging;
- the newer import and export convenience APIs.

## What is not

- Exports that no public header declares, and the Swift API listed above as still lacking.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreTransferable .build/scaffolds/CoreTransferable
Scripts/check-scaffold.py CoreTransferable
```

The check reports six Swift symbols that the SDK's stub does not list: the `body` of `DataRepresentation` and of
`Never`, with their property descriptors, and the builder's `buildBlock` and `buildExpression`. The Swift API
exports them with other signatures than the SDK's.
