# QuartzComposer

The public C and Objective-C interface of QuartzComposer for 64-bit macOS. Its classes have no behavior yet: every method stops the program when it
is called. Four functions that no header declares, and that programs call, are written.

## What is here

- 13 headers, with the declarations the SDK fixes.
- Placeholders for 11 classes and 0 functions (`Sources/Placeholders.m`).
- 64 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

- `Sources/Functions.swift`: the functions without a header. `Private/Sources/QuartzComposerPrivate` has what of them builds on Linux.
  - `QCMD5WithString` gives 16 bytes that tell strings apart.
  - `QCGetIndexedColorSpace` gives one of eleven color spaces, and raises an exception for other numbers. Where Core Graphics doesn't know
    displays, the main display's is sRGB.
  - `GFSetLogMessageCallback` and `QCProFXRegisterAllocationCallbacks` keep the program's functions. Nothing calls them, since no composition runs.

## What is not

- Function-like macros: `QC_CLASS_DEPRECATED_MAC`, `QC_DEPRECATED_MAC`, `QC_GL_CLASS_DEPRECATED`, `QC_GL_DEPRECATED`.
- Declarations the SDK's stub does not export are declared only: `QCCompositionInputRSSArticleDurationKey`, `QCCompositionInputRSSFeedURLKey`, `QCCompositionProtocolRSSVisualizer`.
- The other exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QuartzComposer .build/scaffolds/QuartzComposer
Scripts/check-scaffold.py QuartzComposer
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh QuartzComposer
```
