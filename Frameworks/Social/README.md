# Social

The public C and Objective-C interface of Social for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 5 headers, with the declarations the SDK fixes.
- Placeholders for 2 classes and 0 functions (`Sources/Placeholders.m`).
- 5 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `SOCIAL_CLASS_AVAILABLE`, `SOCIAL_CLASS_AVAILABLE_IOS`, `SOCIAL_CLASS_AVAILABLE_MAC`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Social .build/scaffolds/Social
Scripts/check-scaffold.py Social
```
