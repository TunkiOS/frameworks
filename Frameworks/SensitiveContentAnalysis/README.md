# SensitiveContentAnalysis

The public C and Objective-C interface of SensitiveContentAnalysis for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 2 classes and 0 functions (`Sources/Placeholders.m`).
- 2 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SensitiveContentAnalysis .build/scaffolds/SensitiveContentAnalysis
Scripts/check-scaffold.py SensitiveContentAnalysis
```
