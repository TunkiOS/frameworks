# AVKit

The public C and Objective-C interface of AVKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 11 headers, with the declarations the SDK fixes.
- Placeholders for 7 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `AVKIT_EXCLUDE_VISION_OS_API_AVAILABLE`, `AVKIT_EXCLUDE_VISION_OS_API_UNAVAILABLE`, `AVKIT_ONLY_API_AVAILABLE`, `AVKIT_ONLY_API_DEPRECATED_WITH_REPLACEMENT`, `AVKIT_ONLY_API_UNAVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AVKit .build/scaffolds/AVKit
Scripts/check-scaffold.py AVKit
```
