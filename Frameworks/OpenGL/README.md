# OpenGL

The public C and Objective-C interface of OpenGL for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 19 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 1373 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `CGL_HANDLE_ARB`, `CGL_MACRO_DECLARE_CONTEXT`, `CGL_MACRO_DECLARE_RENDERER`, `CGL_MACRO_DECLARE_VARIABLES`, `OPENGL_AVAILABLE`, `OPENGL_BRIDGED_TYPE`, `OPENGL_DEPRECATED`, `OPENGL_DEPRECATED_MSG`, `OPENGL_ENUM_AVAILABLE`, `OPENGL_ENUM_DEPRECATED`, `OPENGL_ENUM_DEPRECATED_MSG`, `OPENGL_SWIFT_NAME` and 892 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OpenGL .build/scaffolds/OpenGL
Scripts/check-scaffold.py OpenGL
```
