# ComputeGraph

The public C and Objective-C interface of ComputeGraph for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 16 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `PS_AVAILABILE`, `PS_DEPRECATED`, `PS_ENUM`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ComputeGraph .build/scaffolds/ComputeGraph
Scripts/check-scaffold.py ComputeGraph
```
