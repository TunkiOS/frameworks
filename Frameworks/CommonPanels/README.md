# CommonPanels

The public C and Objective-C interface of CommonPanels for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 26 functions (`Sources/Placeholders.m`).
- 17 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeCalibrateEventUPP`, `DisposeCalibrateUPP`, `DisposeCanCalibrateUPP`, `DisposeNColorChangedUPP`, `InvokeCalibrateEventUPP`, `InvokeCalibrateUPP`, `InvokeCanCalibrateUPP`, `InvokeNColorChangedUPP`, `NewCalibrateEventUPP`, `NewCalibrateUPP`, `NewCanCalibrateUPP`, `NewNColorChangedUPP`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CommonPanels .build/scaffolds/CommonPanels
Scripts/check-scaffold.py CommonPanels
```
