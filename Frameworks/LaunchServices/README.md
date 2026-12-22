# LaunchServices

The public C and Objective-C interface of LaunchServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 10 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 77 functions (`Sources/Placeholders.m`).
- 163 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `CS_SWIFT_UNAVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh LaunchServices .build/scaffolds/LaunchServices
Scripts/check-scaffold.py LaunchServices
```
