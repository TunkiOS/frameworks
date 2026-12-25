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
- `Measurement`'s format styles, written by swift-foundation's ICU unit
  formatter: the width, the usage (ICU converts a road distance or a
  person's height to the unit the locale prefers), the number style, and
  temperatures with or without their scale's name. Where Apple's Foundation
  departs from ICU (temperatures are converted but not rounded, durations
  and angles keep their units, US pints have the metric pint's names) it
  follows Apple's, as `Tests/MeasurementFormatStyle.swift` records from
  macOS 27.0.1; `Scripts/test-foundation-measurement-format.sh` runs it
  against a build or, given no directory, against the system's Foundation;
- `Data` has the two-word layout the SDK's interface fixes, which
  swift-foundation builds with `DATA_LEGACY_ABI`; `Tests/DataABI.swift`, run by
  `Scripts/test-foundation-data-abi.sh`, passes one across the library's
  boundary from a program compiled against the SDK;
- `Data`'s Base64 methods take `NSData`'s option types, as the SDK declares
  them; `Scripts/test-foundation-data-base64.sh` runs
  `Tests/DataBase64.swift` against a build or the system's Foundation;
- the number style and localized-decimal regex component of `Decimal`
  under the C structure's name (`NSDecimal.FormatStyle`), as apps built
  against earlier SDKs name it;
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

It is not built by `Scripts/build-overlay.sh`: the types it adds to (`Data`,
`Date`, `URL`, `URLComponents`, `UUID`, `Locale`, `Calendar`,
`AttributedString`, `Decimal` and the format styles) come from the open-source
swift-foundation package (Apache-2.0 with the runtime exception, release
6.4.4), which `Scripts/build-foundation.sh` fetches at a pinned commit, with
`Scripts/swift-foundation.patch`, and compiles together with these sources as
the one module `Foundation`:

    OVERLAY_PLATFORM=macosx OVERLAY_TARGET=arm64-apple-macos26.0 Scripts/build-foundation.sh <output directory>

The patch widens the package's `FOUNDATION_FRAMEWORK` guards to
`FOUNDATION_OBJC_TYPES`, so the Objective-C types of the SDK's headers stand
in for the stand-ins the package declares itself, makes `URL`'s home
directories independent of `FileManager`, and adds `Date.ComponentsFormatStyle`,
which the package only stubs. The build targets the 26 releases, as the
package does (`UTF8Span` and `InlineArray` need them).

On Linux the same script builds it for macOS against the PureDarwin
sysroot, inside the `Docker/darwin-cross` image, once the runtime and the
overlays it imports (Darwin, ObjectiveC, CoreFoundation, Combine, Dispatch
and os) are in the sysroot's `usr/lib/swift`:

    DARWIN_SYSROOT=<sysroot> OVERLAY_PLATFORM=macosx OVERLAY_TARGET=arm64-apple-macos26.0 bash Scripts/build-foundation.sh <output directory>

There the C shims, ICU and the swift-collections modules are compiled
directly by `Scripts/foundation-linux.sh`, with the settings of their own
manifests, instead of by SwiftPM, and `@Observable` expands with the
Linux toolchain's own plugin, `libObservationMacros.so`. The Swift compile and the merged
sources are the Mac's. See [docs/BUILDING-ON-LINUX.md](../../docs/BUILDING-ON-LINUX.md).

`Scripts/check-overlay.sh` against the SDK's `Foundation.tbd` reports about
3,100 Swift symbols missing on macOS arm64, of about 12,000.

What is still missing:

- the symbols above;
- `NSNumber`'s and `NSMeasurement`'s `AnyHashable` representations;
- bookmark data that follows a moved file: a bookmark holds the file's
  path;
- resource values that need a volume or backup service: alias files,
  backup exclusion and hiding are accepted and only remembered;
- doc comments on part of the public declarations (the bridging, number,
  URL error, index set, character set and Combine files in particular).
