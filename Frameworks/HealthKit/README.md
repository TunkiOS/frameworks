# HealthKit

The public C and Objective-C interface of HealthKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 96 headers, with the declarations the SDK fixes.
- Placeholders for 109 classes and 7 functions (`Sources/Placeholders.m`).
- 410 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `HKCharacteristicTypeIdentifierReferenceSex`, `HKQuantityTypeIdentifierHipCircumference`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh HealthKit .build/scaffolds/HealthKit
Scripts/check-scaffold.py HealthKit
```
