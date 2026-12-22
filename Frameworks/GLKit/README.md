# GLKit

The public C and Objective-C interface of GLKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 25 headers, with the declarations the SDK fixes.
- Placeholders for 15 classes and 48 functions (`Sources/Placeholders.m`).
- 13 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `GLKMathDegreesToRadians`, `GLKMathRadiansToDegrees`, `GLKMatrix3Add`, `GLKMatrix3GetColumn`, `GLKMatrix3GetMatrix2`, `GLKMatrix3GetRow`, `GLKMatrix3Make`, `GLKMatrix3MakeAndTranspose`, `GLKMatrix3MakeRotation`, `GLKMatrix3MakeScale`, `GLKMatrix3MakeWithArray`, `GLKMatrix3MakeWithArrayAndTranspose` and 161 more.
- Function-like macros: `OPENGLES_DEPRECATED`.
- Constants whose value could not be read here: `GLKMatrix3Identity`, `GLKMatrix4Identity`, `GLKQuaternionIdentity`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GLKit .build/scaffolds/GLKit
Scripts/check-scaffold.py GLKit
```
