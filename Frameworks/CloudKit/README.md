# CloudKit

The public C and Objective-C interface of CloudKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 54 headers, with the declarations the SDK fixes.
- Placeholders for 89 classes and 0 functions (`Sources/Placeholders.m`).
- 25 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `CK_NEWLY_UNAVAILABLE`, `CK_SWIFT_AVAILABILITY`, `CK_SWIFT_DEPRECATED`, `CK_UNAVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CloudKit .build/scaffolds/CloudKit
Scripts/check-scaffold.py CloudKit
```
