# CoreText

A replacement for Core Text: the C interface, its constants, and the Swift
declarations the SDK keeps in the framework.

## Layout

- `include/CoreText`: the headers. Their declarations match the SDK's on
  macOS, iOS and Mac Catalyst.
- `Private/Sources/CoreTextPrivate`: the logic, in Swift with no Objective-C,
  which builds on Linux too. It is over
  [swift-text](https://github.com/PureSwift/swift-text) (MIT license), which
  reads font files, finds the machine's fonts, shapes text, and sets it in
  lines and frames, with ruby and vertical text. What is here is what only the
  system does: its fonts and their names, traits and sizes, the fonts that
  stand in for others, and Core Text's numbers.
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
  glyphs, their outlines and their colors, matching, cascades, and the system's
  fonts, in every weight and width and monospaced, with letters as far apart as
  their size asks.
- Font collections, and the font manager. Registering lasts as long as the
  program runs; asking for a wider scope is an error.
- Typesetters, lines, runs, glyph info and run delegates: breaking,
  justifying, truncating, carets, bounds and drawing.
- Framesetters and frames of any shape, with holes, in lines that go across or
  down; paragraph styles and tab stops.
- Vertical text, with the glyphs a font has for it, and ruby.
- Line height and text alignment as attributes of `AttributedString`.
- Adaptive image glyphs of `AttributedString`, and their conversions to and from
  `CTAdaptiveImageGlyph`, a class no public header declares.
- 20 functions and 54 constants that no public header declares and SwiftUICore
  binds (`Sources/InterfaceFonts.swift`, `Sources/PrivateConstants.m`): the
  sizes and fonts of styles of text, what descriptors say of themselves, and
  the languages whose letters need taller lines.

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

- Line bounds don't include language extents
  (`kCTLineBoundsIncludeLanguageExtents`). The system's are of no metrics a
  font has, so what they come from can't be told from outside.
- In old fonts with a `morx` table, such as Devanagari Sangam MN, a vowel that is
  drawn before its consonant is of the consonant's run where it has other
  attributes. The system gives such glyphs attributes by their place.
- In a few Arabic fonts, letters that are moved apart keep glyphs that the
  system changes for others, as in Waseem, Diwan Thuluth and the system's own.
- Text in a font made for vertical text that isn't itself vertical has no
  kerning, and its accents follow their letters. The system puts them where they
  would be if the letters were turned.
- A letter with accents that no one font after the first has is drawn in a font
  that has all of it, where the system takes a font for each accent. So is a
  letter of the system's font with a kana mark for voiced sounds. After Hangul
  with an accent of another font the system has a caret inside the character.
- A line may end at another width than the system's where a joiner comes right
  after a space, a tab or a digit, and after a tab before a right stop that the
  text after it is too long for, or that is past the line's width.
- Two accents after a tab that end a line leave the tab as wide as it is; the
  system makes it narrower.
- In text of two directions, carets beside characters that show nothing, such as
  those that set directions, may be at another of the places there.
- An accent after a soft hyphen or a space of no width is a glyph of its own on
  the letter before that, as the system has it. In Menlo the system has one
  glyph for the two, and in its own font its line is a little wider.
- A letter with an accent before a variation selector for pictures is one
  glyph, where the system has two in some fonts, and a letter that keeps its
  font there isn't a run of its own.
- On Linux, the words of Thai, Lao, Burmese and Khmer text come from the ICU that
  Swift has there. Some Thai words begin elsewhere than the system's.

Drawing:

- The edges of glyphs differ a little from the system's.
- Underlines may be a pixel off or thicker by one, or may not follow a baseline
  that is between two pixels, in Courier, Futura and Menlo at a few small sizes
  and in Hiragino Sans at a few more. Their gaps around the marks of a few fonts, such
  as Arial Unicode MS, differ.
- Emoji are drawn in text that takes its color from the context even if that is
  clear, as a program can't ask a context for its color.
- Ruby is drawn in the same place whether or not a program asked for its run's
  positions, which moves the system's.

Fonts:

- FontConfig lists the fonts, so there are more of them than the system tells
  of. Characters a font hasn't are drawn in the fonts the system draws them in,
  by language too, but for about 20 characters in 38,000. By themselves, control
  characters and variation selectors may be given another font than the
  system's. On Linux characters are drawn in the Noto, Liberation and DejaVu
  fonts, where the machine has them.
- A variable font placed by number at a weight that its family names is the
  named font, which the system tells apart in its traits.
- A number of a character collection counts only in fonts whose glyphs are
  numbered by that collection, not in those that would need a map from it.
- A font of the system that a program put elsewhere on its axis of sizes keeps
  its name. A font that a descriptor asks to be drawn for no size
  (`kCTFontOpticalSizeAttribute` of "none") has its letters a little closer or
  further apart than the system's, and New York asked for a size that isn't above
  0 is drawn for its smallest, where the system draws it for its largest. New
  York made from its file says its size where the system's says "auto".
- No font is downloaded or activated, and assets of a bundle have no fonts.
- A descriptor of a family of the font of user interfaces matches no list of
  fonts, takes no style beside the family, and `CTFontCreateCopyWithFamily`
  makes no font of those families.
- A font made by the name `.AppleSystemUIFontBold` shows the name "System Font
  Emphasized", where the system's shows "System Font Bold". One of the second
  family made monospaced shows its PostScript name, and a slanted one made
  narrower is the font of small screens, where the system has the narrow font.
- Fonts of styles of text have the plain, monospaced, compact, serif and rounded
  designs; the soft ones are drawn in the plain one. Those of a watch's styles
  are in the plain design, where the system's are compact. A font says how heavy
  its face is, where the system's says a weight that goes with its style: a Mac's
  second captions say that they are medium and the system's that they are regular.
  A rounded or monospaced font of a style has the name it has by itself, where
  the system's has its face's (`.SFNSRounded-Regular`), and a rounded one asked
  to be italic doesn't say that it is.
- `CTFontGetLanguageAwareOutsets` never has outsets to tell. The system's come
  from no metrics a font has. The characters of
  `CTFontCopySystemUIFontExcessiveLineHeightCharacterSet` are the letters of the
  languages above, marks and emoji; the system's set has more.
- `CTRunGetPositionsPtr` and its like give what they are asked for where the
  system's may give nothing.

The other exports no public header declares are missing, and are listed in
[ABI-UNDOCUMENTED.md](../../docs/ABI-UNDOCUMENTED.md).

The framework is built for macOS and Mac Catalyst. For iOS the font libraries
under it aren't built.
