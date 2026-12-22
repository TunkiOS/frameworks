# OpenCL

The public C and Objective-C interface of OpenCL for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 8 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 157 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `CL_ALIGNED`, `CL_DEPRECATED`, `_CL_STRINGIFY`, `__CL_STRINGIFY`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OpenCL .build/scaffolds/OpenCL
Scripts/check-scaffold.py OpenCL
```
