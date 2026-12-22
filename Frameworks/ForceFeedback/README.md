# ForceFeedback

The public C and Objective-C interface of ForceFeedback for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 3 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 20 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `FFJOFS_BUTTON`, `FFJOFS_POV`, `FFJOFS_SLIDER`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ForceFeedback .build/scaffolds/ForceFeedback
Scripts/check-scaffold.py ForceFeedback
```
