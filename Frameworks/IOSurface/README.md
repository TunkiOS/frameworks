# IOSurface

The public C and Objective-C interface of IOSurface for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 6 headers, with the declarations the SDK fixes.
- Placeholders for 1 class and 51 functions (`Sources/Placeholders.m`).
- 56 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `_IOSurfaceObjToRef`, `_IOSurfaceRefToObj`.
- Function-like macros: `IOSFC_DEPRECATED_MSG`, `IOSFC_IOS_DEPRECATED_MSG`, `IOSFC_SWIFT_NAME`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh IOSurface .build/scaffolds/IOSurface
Scripts/check-scaffold.py IOSurface
```
