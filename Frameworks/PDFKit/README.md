# PDFKit

PDF documents, their pages, annotations and outlines, and the views that show them.

## Layout

- `include/PDFKit`: the declarations the SDK fixes, and the names that Swift has for some of them.
- `Private/Sources/PDFKitPrivate`: where the pages of a view are, which one is current, the way back, scales, turned boxes and
  the font and color operators of annotations. It builds on Linux.
- `Sources`: the classes, in Objective-C, over Core Graphics and AppKit. `Bridge.swift` connects them to the private module.

## Behavior

- Files are read through Core Graphics: pages, attributes, passwords and permissions, outlines, links with named destinations,
  form fields, marks, drawings and notes.
- Annotations are one class with values by key. The older classes for the kinds are there as well, and are what a file's
  annotations are.
- Views show one page, two pages or all of them, scale them to fit, remember the way back, follow links, fill in forms, and put a
  program's own views over pages.
- An unchanged document is written with the bytes that it came from. A changed one becomes a new file: its annotations are part
  of the contents then, apart from links, and turned pages are upright.
- In a new file, an outline item that goes nowhere has the place of its first child, or else the first page, because Core
  Graphics leaves out ones without a place.

## Not implemented

- Text: pages have no string, nothing is found and nothing can be selected. Searching posts its notifications and ends.
- Annotations of a changed document can't be edited any more after it was saved and opened again.
- The appearance that a file has for an annotation. It is drawn from its values.
- Page labels of a file: a page's label is its number.
- Dragging pages in a `PDFThumbnailView`, detecting data, greeking, and recognizing text while saving.
- The options for making pictures smaller while saving. They are ignored.
- Mac Catalyst and iOS: the headers are the ones of macOS.
- Function-like macros: `PDFKIT_AVAILABLE`, `PDFKIT_CLASS_AVAILABLE`, `PDFKIT_CLASS_DEPRECATED`, `PDFKIT_DEPRECATED`,
  `PDFKIT_ENUM_AVAILABLE`, `PDFKIT_ENUM_DEPRECATED`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh PDFKit
swift test --filter PDFKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh PDFKit .build/scaffolds/PDFKit
Scripts/check-scaffold.py PDFKit
```
