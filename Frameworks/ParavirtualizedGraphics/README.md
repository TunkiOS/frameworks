# ParavirtualizedGraphics

The public C and Objective-C interface of ParavirtualizedGraphics for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 5 headers, with the declarations the SDK fixes.
- Placeholders for 3 classes and 3 functions (`Sources/Placeholders.m`).
- 1 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Declarations the SDK's stub does not export are declared only: `PGNewDeviceWithDescriptor`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ParavirtualizedGraphics .build/scaffolds/ParavirtualizedGraphics
Scripts/check-scaffold.py ParavirtualizedGraphics
```
