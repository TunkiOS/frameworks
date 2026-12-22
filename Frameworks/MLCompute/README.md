# MLCompute

The public C and Objective-C interface of MLCompute for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 59 headers, with the declarations the SDK fixes.
- Placeholders for 56 classes and 13 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `MLCOMPUTE_AVAILABLE_STARTING`, `MLCOMPUTE_AVAILABLE_STARTING_BUT_DEPRECATED`, `MLCOMPUTE_AVAILABLE_STARTING_BUT_DEPRECATED_MACOS14`, `MLCOMPUTE_CLASS_AVAILABLE_STARTING`, `MLCOMPUTE_ENUM_AVAILABLE_STARTING`, `MLCOMPUTE_ENUM_AVAILABLE_STARTING_BUT_DEPRECATED`, `MLCOMPUTE_PROTOCOL_AVAILABLE_STARTING`, `MLCOMPUTE_UNAVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MLCompute .build/scaffolds/MLCompute
Scripts/check-scaffold.py MLCompute
```
