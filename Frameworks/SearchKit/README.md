# SearchKit

The public C and Objective-C interface of SearchKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 6 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 70 functions (`Sources/Placeholders.m`).
- 9 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SearchKit .build/scaffolds/SearchKit
Scripts/check-scaffold.py SearchKit
```
