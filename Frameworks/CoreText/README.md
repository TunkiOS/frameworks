# CoreText

A replacement for Core Text: the C interface, its constants, and the Swift
declarations the SDK keeps in the framework.

## Layout

- `include/CoreText`: the headers. Their declarations match the SDK's on
  macOS, iOS and Mac Catalyst.
- `Private/Sources/CoreTextPrivate`: the logic, in Swift with no Objective-C,
  which builds on Linux too. It is over
  [swift-text](https://github.com/PureSwift/swift-text), which shapes text,
  breaks it into lines and sets it in frames,
  [swift-harfbuzz](https://github.com/PureSwift/swift-harfbuzz), which reads
  glyphs, and [FontConfig](https://github.com/PureSwift/FontConfig), which
  lists the machine's fonts. All three have the MIT license.
- `Sources`: the C functions, each a thin layer over `CoreTextPrivate`, and
  `Overlay`, the Swift declarations.
- `Sources/Constants.m` and `Sources/Placeholders.m` are written by
  `Scripts/coretext-placeholders.py`. No function is a placeholder now; one
  that a later SDK adds would be, until it is written, and stop the program.

swift-text uses HarfBuzz, FreeType and FontConfig, which the machine must
have: `brew install harfbuzz freetype fontconfig` on a Mac. Homebrew's are for
macOS only, so for Mac Catalyst `Scripts/build-font-libraries.sh` builds them,
unchanged, from their releases, which it fetches into `.build`. It needs
`brew install meson ninja`.

| Library | Version | License |
|---|---|---|
| HarfBuzz | 15.2.0 | MIT ("Old MIT") |
| FreeType | 2.15.0 | FreeType License |
| FontConfig | 2.18.4 | MIT-style |

`Package.swift` has `CoreTextPrivate` only. A target named `CoreText` would
hide the SDK's module from the other frameworks, so the framework is built by
script:

    FRAMEWORK_TARGET=arm64-apple-macos15.0 Scripts/build-implemented-framework.sh CoreText
    Scripts/test-coretext.sh
    Scripts/test-uikit-coretext.sh

The first can also be given `arm64-apple-ios18.0-macabi`, for Mac Catalyst.

## What works

All 204 documented C functions and 130 constants are written, and so are the
Swift declarations:

- Fonts and descriptors: names, metrics, traits, tables, variations, features,
  glyphs and their outlines, matching, cascades, and the system's fonts, in
  every weight and monospaced, with letters as far apart as their size asks.
- Font collections, and the font manager. Registering lasts as long as the
  program runs; asking for a wider scope is an error.
- Typesetters, lines, runs, glyph info and run delegates: breaking,
  justifying, truncating, carets, bounds and drawing.
- Framesetters and frames of any shape, with holes, in lines that go across or
  down; paragraph styles and tab stops.
- Line height and text alignment as attributes of `AttributedString`.
- Adaptive image glyphs of `AttributedString`, and their conversions to and from
  `CTAdaptiveImageGlyph`, a class no public header declares.

`Scripts/test-coretext.sh` runs the same tests against the system's Core Text
and this one. Both draw with the system's Core Graphics there.
`Scripts/test-coretext-coregraphics.sh` draws with this repository's Core Text
over its Core Graphics, and compares that with the system's two. Core Text uses
only C functions of Core Graphics, which is all that this repository's exports.

## Bridging

`CTFont`, `CTFontDescriptor` and `CTFontCollection` are toll-free bridged with
`NSFont`/`UIFont`, `NSFontDescriptor`/`UIFontDescriptor` and
`NSFontCollection`. When this repository's AppKit or UIKit is loaded, Core Text
hands out objects of those classes, which hold its own, and takes its own back
from any it is given (`Sources/Bridging.swift`). It finds the classes, and the
methods that do this, at run time, so it depends on neither framework. Without
them programs get Core Text's own objects.

Paragraph styles, tab stops and glyph info aren't bridged; an
`NSParagraphStyle` in a string is followed all the same.

A font that was made before AppKit or UIKit was loaded stays Core Text's own.
`CTFontGetSize` of an `NSFont` made with a matrix gives the point size, where
the system's gives 1 and keeps the size in the matrix.

`Scripts/test-font-bridging.sh` runs one program over the system's AppKit and
Core Text and over this repository's. `Scripts/test-uikit-coretext.sh` does so
for UIKit on Mac Catalyst, and runs UIKit's own tests over the system's Core
Text and over this one.

## What differs

Layout:

- Characters of vertical text (`kCTVerticalFormsAttributeName`) are set as
  those of other text are.
- Ruby annotations keep what they are given, but aren't drawn or given room.
- A writing direction attribute counts only as an override.
- Line bounds don't include language extents
  (`kCTLineBoundsIncludeLanguageExtents`).
- A line that is cut may be cut a character away from where the system's is.
- On Linux, the logic finds no words in scripts that put no spaces between them,
  such as Thai.

Drawing:

- Glyphs are drawn as outlines, so color glyphs aren't drawn in color, and
  edges differ a little from the system's.
- Underlines of text with a baseline offset go with the text.
- After a vertical frame is drawn, the text position is where it was.
- `CTLineGetImageBounds` isn't adjusted to a context's pixels.

Fonts:

- FontConfig lists the fonts, so there are more of them than the system tells
  of, and PingFang isn't among them; fallbacks may be of another font.
- Letters of a weight of the system's font move the pen by whole units of the
  font, so a word may be a few hundredths of a point from the system's width.
- No condensed system fonts, or the three of the interface that
  are for few uses (`CTFontUIFontType` 14, 15 and 18).
- Numbers of a character collection are taken as glyph numbers.
- No font is downloaded or activated, and assets of a bundle have no fonts.
- `CTRunGetAdvancesPtr` may give advances where the system's gives none.

Other exports no public header declares are missing, and are listed in
[ABI-UNDOCUMENTED.md](../../docs/ABI-UNDOCUMENTED.md).

The framework is built for macOS and Mac Catalyst. For iOS the font libraries
under it aren't built.
