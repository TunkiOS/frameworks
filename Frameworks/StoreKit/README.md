# StoreKit

The public C and Objective-C interface of StoreKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 27 headers, with the declarations the SDK fixes.
- Placeholders for 19 classes and 1 function (`Sources/Placeholders.m`).
- 15 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `SKLocalizedString`, `SK_EXTERN_CLASS_AVAILABLE`, `SK_EXTERN_CLASS_AVAILABLE_IOS`, `SK_EXTERN_CLASS_AVAILABLE_MAC`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh StoreKit .build/scaffolds/StoreKit
Scripts/check-scaffold.py StoreKit
```
