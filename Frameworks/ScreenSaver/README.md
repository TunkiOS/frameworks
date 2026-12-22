# ScreenSaver

The public C and Objective-C interface of ScreenSaver for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 3 headers, with the declarations the SDK fixes.
- Placeholders for 2 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Inline functions, which compile into the program: `SSCenteredRectInRect`, `SSRandomFloatBetween`, `SSRandomIntBetween`, `SSRandomPointForSizeWithinRect`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ScreenSaver .build/scaffolds/ScreenSaver
Scripts/check-scaffold.py ScreenSaver
```
