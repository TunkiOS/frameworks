# ImageCaptureCore

The public C and Objective-C interface of ImageCaptureCore for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 12 headers, with the declarations the SDK fixes.
- Placeholders for 18 classes and 0 functions (`Sources/Placeholders.m`).
- 51 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `IC_AVAILABLE`, `IC_DEPRECATED`, `IC_DEPRECATED_WITH_REPLACEMENT`, `IC_UNAVAILABLE`, `SuppressPerformSelectorLeakWarning`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ImageCaptureCore .build/scaffolds/ImageCaptureCore
Scripts/check-scaffold.py ImageCaptureCore
```
