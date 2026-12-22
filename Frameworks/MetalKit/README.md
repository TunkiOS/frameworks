# MetalKit

The public C and Objective-C interface of MetalKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 5 headers, with the declarations the SDK fixes.
- Placeholders for 6 classes and 6 functions (`Sources/Placeholders.m`).
- 17 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MetalKit .build/scaffolds/MetalKit
Scripts/check-scaffold.py MetalKit
```
