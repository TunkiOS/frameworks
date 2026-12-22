# ColorSync

The public C and Objective-C interface of ColorSync for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 7 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 60 functions (`Sources/Placeholders.m`).
- 175 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `CS_AVAILABLE_BUT_DEPRECATED`, `CS_AVAILABLE_BUT_DEPRECATED1`, `CS_AVAILABLE_BUT_DEPRECATED2`, `CS_AVAILABLE_BUT_DEPRECATED3`, `CS_AVAILABLE_BUT_DEPRECATED4`, `CS_AVAILABLE_BUT_DEPRECATED5`, `CS_AVAILABLE_DESKTOP`, `CS_AVAILABLE_STARTING`, `CS_AVAILABLE_STARTING1`, `CS_AVAILABLE_STARTING2`, `CS_AVAILABLE_STARTING_IOS`, `GET_CS_AVAIL_BUT_DEPR_MACRO` and 2 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ColorSync .build/scaffolds/ColorSync
Scripts/check-scaffold.py ColorSync
```
