# SharedWithYou

The public C and Objective-C interface of SharedWithYou for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 17 headers, with the declarations the SDK fixes.
- Placeholders for 11 classes and 0 functions (`Sources/Placeholders.m`).
- 2 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports SharedWithYouCore, as the system's does.

## What is not

- Declarations the SDK's stub does not export are declared only: `SWCopyRepresentationTypeIdentifier`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SharedWithYou .build/scaffolds/SharedWithYou
Scripts/check-scaffold.py SharedWithYou
```
