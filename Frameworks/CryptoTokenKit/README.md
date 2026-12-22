# CryptoTokenKit

The public C and Objective-C interface of CryptoTokenKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 13 headers, with the declarations the SDK fixes.
- Placeholders for 33 classes and 0 functions (`Sources/Placeholders.m`).
- 1 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CryptoTokenKit .build/scaffolds/CryptoTokenKit
Scripts/check-scaffold.py CryptoTokenKit
```
