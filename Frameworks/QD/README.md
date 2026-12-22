# QD

The public C and Objective-C interface of QD for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 13 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).
- It re-exports ATSUI, as the system's does.

## What is not

- Function-like macros: `CMProfileMD5AreEqual`, `GETPIXMAPPIXELFORMAT`, `QD_AVAILABLE_BUT_DEPRECATED`, `QD_AVAILABLE_BUT_DEPRECATED_R`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QD .build/scaffolds/QD
Scripts/check-scaffold.py QD
```
