# AE

The public C and Objective-C interface of AE for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 9 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 132 functions (`Sources/Placeholders.m`).
- 4 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `AEDeleteKeyDesc`, `AEGetKeyDesc`, `AEGetKeyPtr`, `AEInitializeDescInline`, `AEPutKeyDesc`, `AEPutKeyPtr`, `AESizeOfKeyDesc`, `DisposeAECoerceDescUPP`, `DisposeAECoercePtrUPP`, `DisposeAEDisposeExternalUPP`, `DisposeAEEventHandlerUPP`, `DisposeOSLAccessorUPP` and 31 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AE .build/scaffolds/AE
Scripts/check-scaffold.py AE
```
