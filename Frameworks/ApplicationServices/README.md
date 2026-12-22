# ApplicationServices

The public C and Objective-C interface of ApplicationServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).
- It re-exports ATS, ColorSync, ColorSyncLegacy, CoreGraphics, CoreServices, CoreText, HIServices, ImageIO, PrintCore, QD, SpeechSynthesis, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ApplicationServices .build/scaffolds/ApplicationServices
Scripts/check-scaffold.py ApplicationServices
```
