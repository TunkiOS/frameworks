# CoreText

The Swift overlay of the `CoreText` module. At present it provides
`AttributedString.AdaptiveImageGlyph`, the image glyph an attributed string
can carry (its HEIC image data, content identifier and description, with
`Codable`, `Hashable` and `Sendable` conformances), and
`CTAdaptiveImageGlyph._adaptiveImageGlyph(convertingFrom:)`, which turns one
into CoreText's Objective-C glyph class. Its declarations are the module's
public API and binary interface, which programs built against the SDK link
to; the code behind them is this project's own.

It is compiled as the module `CoreText` over the SDK's headers, with
`include/` declaring the Objective-C glyph class the public headers omit:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreText <output directory>

which writes `libswiftCoreText.dylib`, installed as
`/usr/lib/swift/libswiftCoreText.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

What it still lacks:

- reading the content identifier and description from the image's
  metadata: both are empty strings after `init(imageContent:)`;
- the SDK ships no `libswiftCoreText.tbd`, so the exported symbols could not
  be compared; `Scripts/check-overlay.sh` reported nothing missing against
  the library's own symbols only.
