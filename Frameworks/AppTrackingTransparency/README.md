# AppTrackingTransparency

The public C and Objective-C interface of AppTrackingTransparency for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 2 headers, with the declarations the SDK fixes.
- Placeholders for 1 class and 0 functions (`Sources/Placeholders.m`).
- 2 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `AppTrackingTransparencyVersionString`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AppTrackingTransparency .build/scaffolds/AppTrackingTransparency
Scripts/check-scaffold.py AppTrackingTransparency
```
