# CoreSpotlight

The public C and Objective-C interface of CoreSpotlight for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 20 headers, with the declarations the SDK fixes.
- Placeholders for 14 classes and 0 functions (`Sources/Placeholders.m`).
- 15 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `CS_AVAILABLE`, `CS_CLASS_AVAILABLE`, `CS_DEPRECATED`.
- Constants whose value could not be read here: `CoreSpotlightVersionString`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreSpotlight .build/scaffolds/CoreSpotlight
Scripts/check-scaffold.py CoreSpotlight
```
