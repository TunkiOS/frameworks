# MPSFunctions

The public C and Objective-C interface of MPSFunctions for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 5 headers, with the declarations the SDK fixes.
- Placeholders for 2 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `MPSF_AVAILABLE_STARTING`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MPSFunctions .build/scaffolds/MPSFunctions
Scripts/check-scaffold.py MPSFunctions
```
