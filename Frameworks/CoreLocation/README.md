# CoreLocation

The public C and Objective-C interface of CoreLocation for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 29 headers, with the declarations the SDK fixes.
- Placeholders for 19 classes and 0 functions (`Sources/Placeholders.m`).
- 3 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports _LocationEssentials, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreLocation .build/scaffolds/CoreLocation
Scripts/check-scaffold.py CoreLocation
```
