# UIFoundation

The classes AppKit and UIKit share, in one framework under both. On the
system neither AppKit's nor UIKit's own binary has a paragraph style or a
text shadow: they are UIFoundation's, a private framework that AppKit and
UIKitCore re-export, so a program that names `NSParagraphStyle` is bound to
AppKit on macOS and to UIKit on iOS and Mac Catalyst, and gets the same class
from both. This framework is that layer here, so that a process with this
repository's AppKit and UIKit both loaded, as every Mac Catalyst process
has, holds one implementation of each class.

It is a clean-room implementation: Objective-C headers of its own
(`include/UIFoundation`) and Swift with `@objc @implementation` (`Sources`).
UIFoundation has no public header and no documentation. What is taken from
the system is its name, its install name and the classes it exports, read
from the SDK's `.tbd` stubs and, for a running system, with
`class_getImageName`; the classes themselves are public API of AppKit and
UIKit, written from their documentation, the SDK's headers and observation
through that public API.

## What is in it

| Class | Notes |
|---|---|
| `NSParagraphStyle`, `NSMutableParagraphStyle` | every property, the twelve default tab stops, copying, equality, description, archiving |
| `NSTextTab` | alignment, location, options, the older stop types, column terminators, description, archiving |
| `NSShadow` | offset, blur, color, equality, description, archiving, `set` |
| `NSStringDrawingContext` | the smallest scale allowed, the scale and bounds of the last measuring or drawing, and the sixteen properties private to the system that SwiftUICore sets and reads (kept, not acted on) |
| `NSAdaptiveImageGlyph` | the class and its members; no content makes a glyph (see below) |
| `NSAdaptiveImageGlyphAttributeName` | the one constant kept here, since SwiftUICore links it (see below) |
| `NSTextGraphicsContextProvider` | private to the system; the class that answers for colors and contexts, named once in a process, and making a context the current one |
| `NSTextList` | the markers of every numbering and bullet format, copying, archiving |
| `NSTextBlock`, `NSTextTable`, `NSTextTableBlock` | sizes, edge widths, colors, cells, AppKit's layout rectangles and background, copying, archiving |
| `NSTextAttachment` | data, type, file, picture, bounds, AppKit's cell, the room taken on a line, archiving |
| `NSTextAttachmentViewProvider` | the view and its bounds, and the classes registered by file type |

The same program tests this framework and the system's
(`Scripts/test-uifoundation.sh`, as a macOS and as a Mac Catalyst program),
so every behavior the tests pin is one the system has on macOS 27.0 and
Mac Catalyst 27.0. One check runs for this framework only: writing a
measuring's results into a drawing context through
`_compatRecordScaleFactor:totalBounds:`, which the system's class does not
have; against the system the same test measures a string with AppKit's or
UIKit's `boundingRectWithSize:options:context:` instead. Where the two
platforms differ the framework follows the process it is in: the tightening
factor of a new paragraph style is 0 in an AppKit process and 0.05 in a
UIKit one, and a UIKit style keeps and archives a factor that an AppKit
one does not tell from none (`Sources/NSParagraphStyle.swift`, `keptFactor`).

## Where the system keeps the shared classes

`Tests/Integration/SystemSharedClassImages.m` records it, for macOS 27.0 and
Mac Catalyst 27.0 with the 27.3 SDK; the script above runs it.

- UIFoundation
  (`/System/Library/PrivateFrameworks/UIFoundation.framework/Versions/A/UIFoundation`,
  without `Versions/A` on iOS): the paragraph styles, tab stops, text lists,
  blocks and tables, `NSShadow`, `NSStringDrawingContext`,
  `NSAdaptiveImageGlyph`, `NSTextAttachment` and its view provider,
  `NSDataAsset`, and the text system (`NSTextStorage`, `NSLayoutManager`,
  `NSTextContainer` and the TextKit 2 classes).
- CollectionViewCore (`/System/Library/PrivateFrameworks/CollectionViewCore.framework/Versions/A/CollectionViewCore`):
  the twelve `NSCollectionLayout` classes and `NSDiffableDataSourceSnapshot`.
- CoreAutoLayout: `NSLayoutConstraint`, `NSLayoutAnchor`, the two axis
  anchors and `NSLayoutDimension`. The SDK's stubs list them under
  Foundation, which is where programs bind them.

`AppKit.tbd` and `UIKit.tbd` carry the stubs of UIFoundation and
CollectionViewCore as libraries AppKit and UIKitCore re-export.

## How AppKit and UIKit use it

Both list it in `Dependencies` and `Reexports`, so each is linked to it and
re-exports it: a program linked to either finds the classes there, as with
the SDK. SwiftUICore links it too, which is how it has the text classes without
linking a kit. Neither kit imports this framework's headers. Each declares the classes
in its own public headers, with its own enumerations and color class, and
this framework's headers declare the same members with plain integers and
`id`, so the two agree on every selector and type encoding.

What a framework needs beyond the public members goes through a selector
named `_compat…`, declared in its own header:

- `-[NSStringDrawingContext _compatRecordScaleFactor:totalBounds:]`, by
  which string drawing writes its results into a context.

This framework links neither AppKit nor UIKit. It finds what it needs of
them by name at run time (`Sources/Kit.swift`): the color class for a
shadow's default color (`UIColor` in a UIKit process, `NSColor` in an AppKit
one), the image class for a picture's data, the cell class of an attachment,
and AppKit's current graphics context for `-[NSShadow set]` and the background
of a text block.

The arrays of lists and blocks of a paragraph style are kept as the objects they came in as and handed back
untouched (`Sources/NSParagraphStyleBlocks.m`).

## Not here yet

- The other classes the system keeps in UIFoundation, which AppKit and UIKit
  still implement each on its own: `NSDataAsset`, `NSTextStorage`,
  `NSLayoutManager`, `NSTextContainer` and the TextKit 2 classes. The text
  classes lay text out with engines in `AppKitPrivate` and `UIKitPrivate`,
  which would have to come here with them. The
  constants (`NSParagraphStyleAttributeName`, `NSShadowAttributeName` and
  the rest) stay in AppKit and UIKit too, but for
  `NSAdaptiveImageGlyphAttributeName`, which SwiftUICore links and which is
  here for it. Both kits re-export it.
- No measuring reads what a drawing context is asked for below its public
  interface (baselines, a line count, a line limit, a kept layout) or writes
  those results: the properties hold what they are set to. On the system a
  measuring fills them in, so text SwiftUICore measures here has no
  baselines and no line count.
- String drawing in this repository's kits does not ask
  `NSTextGraphicsContextProvider` for its contexts. The color class it falls
  back to was observed on macOS and Mac Catalyst (`NSColor` in both), not on
  iOS, where it answers `UIColor`.
- The collection layouts and the diffable snapshot are in
  [CollectionViewCore](../CollectionViewCore/README.md), and the constraint
  and its anchors in [CoreAutoLayout](../CoreAutoLayout/README.md).
- An attachment with nothing to show takes the room the system gives it, 32
  points square, but draws nothing: the system draws a picture of a document
  there. An attachment with a picture makes no file of it, as the system's
  does, and an AppKit cell that was set is not archived with its attachment,
  as the system's is.
- `-[NSShadow set]` does nothing in a UIKit process: what it sets there has
  not been observed.
- `NSAdaptiveImageGlyph` accepts no content, so no glyph can be made or read
  from an archive. The format of a glyph's content is not published, and no
  data written for the tests made a glyph on the system either: bytes that
  are no image, a PNG image, and HEIC images of one and of several pictures
  all gave nil on macOS 27.0 and Mac Catalyst 27.0. Content the system
  accepts has not been observed.
- A paragraph style read from an archive that held only a heading level was
  refused by the system (macOS 27.0 and Mac Catalyst 27.0); it is read here.
  What the system wants beside the level was not looked for.
- In a test process on a Mac the system's UIFoundation is loaded as well, by
  the system frameworks this repository's link, and the Objective-C runtime
  then names both for each class. A class looked up by name there (an
  archive's, for one) is the system's. The scripts that test Mac Catalyst
  programs with this repository's AppKit avoid it: they have the system's
  frameworks load this copy instead (`darwin_shared_frameworks` in
  `Scripts/darwin-toolchain.sh`). A macOS program of this repository's AppKit
  cannot be run that way: the system's AppKit is loaded in it too, and calls
  members of the system's UIFoundation that are not public and not here.
