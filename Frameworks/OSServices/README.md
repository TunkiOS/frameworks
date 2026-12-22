# OSServices

The public C and Objective-C interface of OSServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 12 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 133 functions (`Sources/Placeholders.m`).
- 33 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeKCCallbackUPP`, `DisposeSleepQUPP`, `InvokeKCCallbackUPP`, `InvokeSleepQUPP`, `KeychainManagerAvailable`, `NewKCCallbackUPP`, `NewSleepQUPP`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OSServices .build/scaffolds/OSServices
Scripts/check-scaffold.py OSServices
```
