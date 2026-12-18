# Foundation

The Swift overlay of the `Foundation` module: the Swift API that sits on
Foundation's Objective-C classes, which programs built against the SDK
link to. Its declarations are the module's public API and binary
interface; the code behind them is this project's own.

It provides:

- bridging between Swift values and Objective-C objects: `Array`,
  `Dictionary`, `Set`, `String`, the numeric types, `CGPoint`, `CGSize`
  and `CGRect` (as `NSValue`), `NSRange`, `Range` bridging, `CVarArg`
  encodings, `AnyHashable` representations, `ReferenceConvertible`;
- errors: `NSError` as a Swift `Error`, `CustomNSError`, `CocoaError`,
  `POSIXError` and `URLError` bridging, and the runtime's error
  conversion entry points;
- value types over reference classes: `CharacterSet`, `IndexSet`,
  `Measurement`, `Notification`, `URLRequest`;
- `NSString`'s API on Swift strings, `String`'s byte and file
  initializers, `NSScanner`, `NSFileHandle`, `NSFileManager`,
  `NSKeyedUnarchiver` and `NSSortDescriptor` members;
- file URLs' resource values and bookmark data;
- localized strings and attributed strings: `String.LocalizationValue`,
  `AttributedString` bridging to `NSAttributedString`, Markdown parsing,
  `PresentationIntent` and `Morphology`;
- `URLSession`'s async methods and the asynchronous byte sequences of a
  response or a URL, and Combine adoptions: publishers for notifications,
  timers, key-value observing and `URLSession`, and `RunLoop` and
  `OperationQueue` as schedulers.

It is compiled as the module `Foundation`:

    OVERLAY_TARGET=arm64-apple-macos15.0 Scripts/build-overlay.sh Foundation <output directory>

which writes `libswiftFoundation.dylib`, installed as
`/usr/lib/swift/libswiftFoundation.dylib`.

Build status: it does not build yet. The sources are the part of the
module that adds to the value types `Data`, `Date`, `URL`, `URLComponents`,
`UUID`, `Locale`, `Calendar`, `AttributedString`, `Decimal` and the
format styles. Those types are not in the SDK's headers or in any overlay
of this repository, so the compiler reports about 700 errors for them
(`cannot find type 'Data' in scope` and the like) on every target. The
module builds once a layer that declares those types exists beside it;
until then it has no support files (`module-name`, `platform`, `include/`,
`swiftc-flags`) either, as none is needed.

What is still missing:

- the build above, and so a comparison of exported symbols with the SDK's
  `libswiftFoundation.tbd` by `Scripts/check-overlay.sh`;
- `NSNumber`'s and `NSMeasurement`'s `AnyHashable` representations;
- bookmark data that follows a moved file: a bookmark holds the file's
  path;
- resource values that need a volume or backup service: alias files,
  backup exclusion and hiding are accepted and only remembered;
- doc comments on part of the public declarations (the bridging, number,
  URL error, index set, character set and Combine files in particular).
