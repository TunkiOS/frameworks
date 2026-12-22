# CompositorServices

The public C and Objective-C interface of CompositorServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 16 headers, with the declarations the SDK fixes.
- Placeholders for 4 classes and 115 functions (`Sources/Placeholders.m`).
- 1 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `CP_OBJECT_DECL`, `CP_OBJECT_DECL_`, `CP_OBJECT_DECL_1`, `CP_OBJECT_DECL_2`, `CP_OBJECT_DECL_3`, `CP_OBJECT_DECL_BASE`, `CP_OBJECT_NAME`, `CP_STRUCT_REF`, `CP_STRUCT_REF_`, `CP_STRUCT_REF_1`, `CP_STRUCT_REF_2`, `CP_STRUCT_REF_3` and 3 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CompositorServices .build/scaffolds/CompositorServices
Scripts/check-scaffold.py CompositorServices
```
