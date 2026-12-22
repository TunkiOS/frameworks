# CoreML

The public C and Objective-C interface of CoreML for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 72 headers, with the declarations the SDK fixes.
- Placeholders for 49 classes and 1 function (`Sources/Placeholders.m`).
- 8 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `MODELCOLLECTION_SUNSET`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreML .build/scaffolds/CoreML
Scripts/check-scaffold.py CoreML
```
