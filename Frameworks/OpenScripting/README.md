# OpenScripting

The public C and Objective-C interface of OpenScripting for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 9 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 69 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `DisposeOSAActiveUPP`, `DisposeOSACreateAppleEventUPP`, `DisposeOSASendUPP`, `InvokeOSAActiveUPP`, `InvokeOSACreateAppleEventUPP`, `InvokeOSASendUPP`, `NewOSAActiveUPP`, `NewOSACreateAppleEventUPP`, `NewOSASendUPP`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OpenScripting .build/scaffolds/OpenScripting
Scripts/check-scaffold.py OpenScripting
```
