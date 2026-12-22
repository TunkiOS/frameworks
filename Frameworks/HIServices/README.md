# HIServices

The public C and Objective-C interface of HIServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 20 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 171 functions (`Sources/Placeholders.m`).
- 27 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeIconActionUPP`, `DisposeIconGetterUPP`, `InvokeIconActionUPP`, `InvokeIconGetterUPP`, `NewIconActionUPP`, `NewIconGetterUPP`.
- Constants whose value could not be read here: `kAXTrustedCheckOptionTargetBundleIdentifier`, `kAXTrustedCheckTargetAllApplications`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh HIServices .build/scaffolds/HIServices
Scripts/check-scaffold.py HIServices
```
