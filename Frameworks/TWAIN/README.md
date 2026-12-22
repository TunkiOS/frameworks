# TWAIN

The public C and Objective-C interface of TWAIN for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 1 function (`Sources/Placeholders.m`).

## What is not

- Declarations the SDK's stub does not export are declared only: `DS_Entry`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh TWAIN .build/scaffolds/TWAIN
Scripts/check-scaffold.py TWAIN
```
