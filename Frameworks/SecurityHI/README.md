# SecurityHI

The public C and Objective-C interface of SecurityHI for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 26 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `DisposeURLNotifyUPP`, `DisposeURLSystemEventUPP`, `InvokeURLNotifyUPP`, `InvokeURLSystemEventUPP`, `NewURLNotifyUPP`, `NewURLSystemEventUPP`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SecurityHI .build/scaffolds/SecurityHI
Scripts/check-scaffold.py SecurityHI
```
