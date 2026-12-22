# MPSCore

The public C and Objective-C interface of MPSCore for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 11 headers, with the declarations the SDK fixes.
- Placeholders for 18 classes and 8 functions (`Sources/Placeholders.m`).
- 1 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `MPSDataTypeBitsCount`, `MPSFindIntegerDivisionParams`, `MPSGetCustomKernelBatchedDestinationIndex`, `MPSGetCustomKernelBatchedSourceIndex`, `MPSGetCustomKernelBroadcastSourceIndex`, `MPSGetCustomKernelMaxBatchSize`, `MPSSizeofMPSDataType`.
- Function-like macros: `MPS_AVAILABLE_STARTING`, `MPS_AVAILABLE_STARTING_BUT_DEPRECATED`, `MPS_CLASS_AVAILABLE_STARTING`, `MPS_ENUM_AVAILABLE_STARTING`, `MPS_ENUM_AVAILABLE_STARTING_BUT_DEPRECATED`, `MPS_SWIFT_NAME`, `MPS_UNAVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MPSCore .build/scaffolds/MPSCore
Scripts/check-scaffold.py MPSCore
```
