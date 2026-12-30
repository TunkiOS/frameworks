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
  `Measurement`, `Notification`, `URLRequest`, and on macOS, the only system
  whose SDK has it, `AffineTransform`;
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
- `NSString`'s API on Swift strings, and `String`'s byte and file
  initializers;
- the Swift API of Foundation's Objective-C classes: `Scanner`, which goes by
  whole characters; `FileHandle`, with its bytes as an asynchronous sequence;
  `FileManager`, `NotificationCenter` with its typed messages, `Progress`,
  `UndoManager`, `NSData` as a collection, `NSItemProvider`,
  `NSSortDescriptor`, `NSDictionary`'s subscripts and the locks; and
  `NSCoder`'s, `NSKeyedArchiver`'s and `NSKeyedUnarchiver`'s, which decode under
  secure coding the classes that are asked for (and, as Apple's, strings and
  numbers in a list of any);
- file URLs' resource values, which are `NSURL`'s, read and set, and bookmark
  data;
- localized strings and attributed strings: `String.LocalizationValue`,
  `AttributedString` bridging to `NSAttributedString`, Markdown parsing,
  `PresentationIntent` and `Morphology`;
- `URLSession`'s async methods and web socket messages, the asynchronous byte
  sequences of a response or a URL, and the lines of any such sequence; and
  Combine adoptions: publishers for notifications, timers, key-value observing
  and `URLSession`, and `RunLoop` and `OperationQueue` as schedulers.

It is the module `Foundation`, in `libswiftFoundation.dylib`, installed as
`/usr/lib/swift/libswiftFoundation.dylib`.

It is not built by `Scripts/build-overlay.sh`: the types it adds to (`Data`,
`Date`, `URL`, `URLComponents`, `UUID`, `Locale`, `Calendar`,
`AttributedString`, `Decimal` and the format styles) come from the open-source
swift-foundation package (Apache-2.0 with the runtime exception, release
6.4.4), which `Scripts/build-foundation.sh` fetches at a pinned commit, with
`Scripts/swift-foundation.patch`, and compiles together with these sources as
the one module `Foundation`:

    OVERLAY_PLATFORM=macosx OVERLAY_TARGET=arm64-apple-macos26.0 Scripts/build-foundation.sh <output directory>

The patch is written against the package's own sources, and

- widens its `FOUNDATION_FRAMEWORK` conditions to `FOUNDATION_OBJC_TYPES`
  where the Objective-C types of the SDK's headers have the place of those the
  package declares itself: the options of `Data`, comparison results, string
  encodings, locales' and time zones' enumerations, resource keys and the
  file manager's options;
- leaves out the package's `NotificationCenter`, `ProcessInfo` and `Progress`,
  which would hide the Objective-C classes, and has its typed notification
  messages post and observe through `NSNotificationCenter`;
- makes `URL`'s home directories independent of `FileManager`;
- folds the case of characters with the standard library's own data, where the
  package stops the program;
- adds `Date.ComponentsFormatStyle`, which the package only stubs, with tests.

`Scripts/build-foundation.sh` changes the merged sources further: the package's
file manager stays inside the module as `_SwiftFileManager`, its stand-ins for
`Bundle` and `Measurement`'s format styles go, and a few things it keeps for
Apple's build (dates coded with a `DateFormatter`, predicates with
`localizedStandardContains`, archived attributes and `PropertyListFormat`)
are kept here too. The build targets the 26 releases, as the package does
(`UTF8Span` and `InlineArray` need them).

On Linux the same script builds it for macOS against the
sysroot, inside the `Docker/darwin-cross` image, once the runtime and the
overlays it imports (Darwin, ObjectiveC, CoreFoundation, Combine, Dispatch
and os) are in the sysroot's `usr/lib/swift`:

    DARWIN_SYSROOT=<sysroot> OVERLAY_PLATFORM=macosx OVERLAY_TARGET=arm64-apple-macos26.0 bash Scripts/build-foundation.sh <output directory>

There the C shims, ICU and the swift-collections modules are compiled
directly by `Scripts/foundation-linux.sh`, with the settings of their own
manifests, instead of by SwiftPM, and `@Observable` expands with the
Linux toolchain's own plugin, `libObservationMacros.so`. The Swift compile and
the merged sources are the Mac's, but for the members of `NSDecimalNumber` that
take or give a `Decimal` (`Sources/DecimalNumbers.swift`), which the SDK's
headers declare and the sysroot's leave to Swift. See
[docs/BUILDING-ON-LINUX.md](../../docs/BUILDING-ON-LINUX.md).

## Tests

`Scripts/test-foundation-additions.sh` runs the programs in `Tests/` for the
Swift API on Objective-C classes, string bridging, asynchronous lines, resource
values, keyed coding, attribute and measurement coding, collection differences,
`AffineTransform`, bookmark files, decimal numbers and the values a localized
string interpolates without a specifier. Given a build's
directory it tests that; given none, the system's Foundation, which their
expectations were taken from on macOS 27.0.1. `Tests/DecimalNumbers.swift` runs
against a build only with the sysroot's headers.

## What is missing

`CHECK_ARCH=arm64 Scripts/check-overlay.sh` against the SDK's `Foundation.tbd`
reports about 2,700 Swift symbols missing on macOS, of about 14,800. Among them,
or not as Apple's:

- `NSNumber`'s and `NSMeasurement`'s `AnyHashable` representations;
- about a third of `URLResourceValues`' properties, some setters of the others
  (the dates among them), and `URL`'s methods for cached and temporary
  values: values are read anew each time, where Apple's `URL` keeps them for a
  while;
- searching strings: `range(of:)` finds code units, as `NSString` does, and
  Apple's whole characters, and `compare` without regard to case doesn't know
  letters outside the first plane;
- bookmark data that follows a moved file: a bookmark holds the file's
  path, and a file it is written to is no alias to the system;
- searching an `AttributedString` without regard to diacritics or width, which
  stops the program, as swift-foundation doesn't have it;
- the null device's `write(contentsOf:)` throwing: Apple's takes the bytes in
  most programs and throws a closed handle's error in some, built from the same
  source; here it always takes them;
- `Scanner.scanDecimal()`, and `Decimal as NSDecimalNumber`;
- some errors: an atomic write to a directory's path gives Cocoa's 512, not
  4, and `bookmarkData()` of a URL that isn't a file's throws 262, where
  Apple's gives data;
- a byte that comes to a pipe after a waiting read of `FileHandle.bytes` was
  cancelled: it is lost, where Apple's gives it to the next reader;
- two interpolations of a localized string: a placeholder without a specifier,
  and a part of an attributed string (`AttributedSubstring`); and `Float80` as a
  number a localized string interpolates, which the SDK has for x86_64;
- doc comments on part of the public declarations (the bridging, number,
  URL error, index set, character set and Combine files in particular).
