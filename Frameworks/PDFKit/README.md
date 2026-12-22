# PDFKit

The public C and Objective-C interface of PDFKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 33 headers, with the declarations the SDK fixes.
- Placeholders for 29 classes and 0 functions (`Sources/Placeholders.m`).
- 166 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `PDFKIT_AVAILABLE`, `PDFKIT_CLASS_AVAILABLE`, `PDFKIT_CLASS_DEPRECATED`, `PDFKIT_DEPRECATED`, `PDFKIT_ENUM_AVAILABLE`, `PDFKIT_ENUM_DEPRECATED`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh PDFKit .build/scaffolds/PDFKit
Scripts/check-scaffold.py PDFKit
```
