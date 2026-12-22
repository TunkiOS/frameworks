# FSKit

The public C and Objective-C interface of FSKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 24 headers, with the declarations the SDK fixes.
- Placeholders for 57 classes and 3 functions (`Sources/Placeholders.m`).
- 6 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `FSKIT_API_INTRODUCED_V1_DEPRECATED_V3_WITH_REPLACEMENT`.
- Constants whose value could not be read here: `FSKitVersionString`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh FSKit .build/scaffolds/FSKit
Scripts/check-scaffold.py FSKit
```
