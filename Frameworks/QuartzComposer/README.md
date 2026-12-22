# QuartzComposer

The public C and Objective-C interface of QuartzComposer for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 13 headers, with the declarations the SDK fixes.
- Placeholders for 11 classes and 0 functions (`Sources/Placeholders.m`).
- 64 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `QC_CLASS_DEPRECATED_MAC`, `QC_DEPRECATED_MAC`, `QC_GL_CLASS_DEPRECATED`, `QC_GL_DEPRECATED`.
- Declarations the SDK's stub does not export are declared only: `QCCompositionInputRSSArticleDurationKey`, `QCCompositionInputRSSFeedURLKey`, `QCCompositionProtocolRSSVisualizer`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QuartzComposer .build/scaffolds/QuartzComposer
Scripts/check-scaffold.py QuartzComposer
```
