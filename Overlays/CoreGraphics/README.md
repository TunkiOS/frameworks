# CoreGraphics

The Swift overlay of the `CoreGraphics` module: the Swift API of the
CoreGraphics framework (geometry initializers, constants, coding and
reflection for `CGPoint`, `CGSize`, `CGRect`, `CGVector` and
`CGAffineTransform`; the path, context, color, color space and image
members over the Swift-private C calls; the math functions over `CGFloat`;
tone mapping; adaptive bitmap contexts; rendering buffer providers; tagged
PDF structure elements) and the C forms that programs built with Swift 4
and 5 still link. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own, written from the API the SDK declares and
checked against what the system's library does.

It is compiled as the module `CoreGraphics` over the SDK's C headers, so
its symbols are the overlay's:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreGraphics <output directory>

which writes `libswiftCoreGraphics.dylib`, installed as
`/usr/lib/swift/libswiftCoreGraphics.dylib`. It builds for
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`. `swiftc-flags` makes the library
force-loadable (`-autolink-force-load`).

## What belongs here

Since macOS 13 the SDK has no Swift overlay library of CoreGraphics:
`usr/lib/swift/libswiftCoreGraphics.tbd` only re-exports the framework,
whose own binary holds the Swift API, and `CGFloat` moved to the
CoreFoundation overlay (still named `CoreGraphics.CGFloat`, by
`@_originallyDefinedIn`). Programs built against the Swift 5.0 SDK bind all
of it to `libswiftCoreGraphics.dylib`; programs built since bind the
framework's Swift symbols to `CoreGraphics.framework`. So this library has
both: the 5.0 overlay's API and the framework's public Swift API.

`CGFloat` itself, its conformances and the conversions of the integer and
floating-point types from it are not here: they belong to the
CoreFoundation overlay (`Darwin/CoreFoundation`), as in the SDK. The math
functions over `CGFloat` (`sin`, `pow`, ...), `CGFloat.min`/`max`,
`CGFLOAT_MIN`/`MAX` and `%` are the framework's, so they are here.

## Approximations

- `CGColor` and `CGColorSpace` coding and `CGColorCreateWithPropertyList` /
  `CGColorCopyPropertyList` use a form of this project's own: a color space
  as its name, or its ICC profile when it has none; a color as its color
  space and components. The system's form isn't documented.
  `CGColorSpaceCreateWithPropertyList` / `CopyPropertyList` here are the
  Swift entry points only.
- The nearly-equal comparisons (`CGPointNearlyEqualToPoint` and the rest)
  use a relative tolerance of 16 units in the last place when none is
  given; the system's default isn't published.
- The path operations return an empty path (stroking, the boolean
  operations) or the path itself (dashing, normalizing, flattening) when
  the C call gives none, where the interface promises a path.
- An adaptive context's `onAllocate` provider is passed to CoreGraphics
  retained.
- A PDF structure element's language is set from
  `Locale.Language.minimalIdentifier`.

## What check-overlay still reports

`Scripts/check-overlay.sh` against the framework's `CoreGraphics.tbd`
reports 956 symbols missing, which are:

- those of `CGFloat` (type, metadata, conformances, conversions): the
  CoreFoundation overlay's, above;
- the framework's SPI, which its tbd exports but no public interface
  declares: `Region` and its options, points and operations; the
  `PDFObjectType` / `PDFReferenceType` protocols and the Swift members of
  `CGPDFArray`, `CGPDFDictionary`, `CGPDFObject`, `CGPDFStream` and
  `CGPDFString`; `CastOverride`, `CodingOverride(s)` and the
  `OptionsTopLevelEncoder`/`Decoder`; `NearlyEquatable`; `FloatRangeExpression`
  and `bounded` on `CGFloat` ranges; the `CGColorSpace` constants;
  `CGPoint.Interpolator`; `CGRect.area`/`unit`; `CGSize`/`CGVector`
  `angle`/`length`/`lengthSquared`.

Members that the interface emits into programs but the framework exports for
programs built against earlier SDKs (`CGRect.minX`, `CGBitmapInfo.alpha`, the
image-format descriptions, ...) are inlinable here, which exports their
symbols as well.
