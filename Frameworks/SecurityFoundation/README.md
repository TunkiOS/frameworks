# SecurityFoundation

The public C and Objective-C interface of SecurityFoundation for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 3 headers, with the declarations the SDK fixes.
- Placeholders for 1 class and 0 functions (`Sources/Placeholders.m`).
- It re-exports Security, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SecurityFoundation .build/scaffolds/SecurityFoundation
Scripts/check-scaffold.py SecurityFoundation
```
