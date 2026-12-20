# UniformTypeIdentifiers

The Swift overlay of the `UniformTypeIdentifiers` module: the `UTType`
struct, `UTTagClass`, the system's built-in types (`UTType.png`,
`.json`, `.pdf` and the rest), the `URL` helpers that take a `UTType`
(`appendingPathComponent(_:conformingTo:)`, `appendingPathExtension(for:)`
and their mutating forms), and `URLResourceValues.contentType`. Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own.

`UTType` is a thin value over the framework's Objective-C type class
(imported into Swift as `UTTypeReference`): lookups, conformance and tag
queries are forwarded to it, and the built-in types are named by their
identifiers.

It is compiled as the module `UniformTypeIdentifiers` over the SDK's
headers, for macOS, iOS and the iOS simulator:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh UniformTypeIdentifiers <output directory>

which writes `libswiftUniformTypeIdentifiers.dylib`, installed as
`/usr/lib/swift/libswiftUniformTypeIdentifiers.dylib`. The SDK ships this
module's framework, so the build links it.

`Scripts/check-overlay.sh` (with `CHECK_ARCH=x86_64`) compares its symbols
with the SDK's `libswiftUniformTypeIdentifiers.tbd`. What it still lacks:

- the `NSItemProvider` methods that take a `UTType` (the initializer with
  `contentsOf:contentType:`, `loadDataRepresentation`,
  `loadFileRepresentation`, `registerDataRepresentation`,
  `registerFileRepresentation`);
- the extra initializers and conformance descriptors of `UTType`, and
  `UTHardwareColor`;
- the underscore-prefixed members the library exports without a public
  declaration (`UTType._enumerateAllDeclaredTypes(using:)`,
  `_types(identifiers:)`, the device and folder types such as `_macBook`
  and `_libraryFolder`, and the named-constant tables);
- property descriptors for the built-in types (key paths to them).
