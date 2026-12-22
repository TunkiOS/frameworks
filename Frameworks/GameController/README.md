# GameController

The public C and Objective-C interface of GameController for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 65 headers, with the declarations the SDK fixes.
- Placeholders for 38 classes and 14 functions (`Sources/Placeholders.m`).
- 354 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `GCPoint2Equal`, `GCPoint2Make`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GameController .build/scaffolds/GameController
Scripts/check-scaffold.py GameController
```
