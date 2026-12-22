# BackgroundAssets

The public C and Objective-C interface of BackgroundAssets for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 17 headers, with the declarations the SDK fixes.
- Placeholders for 7 classes and 0 functions (`Sources/Placeholders.m`).
- 8 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports CloudKit, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh BackgroundAssets .build/scaffolds/BackgroundAssets
Scripts/check-scaffold.py BackgroundAssets
```
