# EventKit

The public C and Objective-C interface of EventKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 19 headers, with the declarations the SDK fixes.
- Placeholders for 17 classes and 0 functions (`Sources/Placeholders.m`).
- 2 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `DATETIME_COMPONENTS_DO_NOT_USE`, `DATE_COMPONENTS_DO_NOT_USE`, `EK_LOSE_FRACTIONAL_SECONDS_DO_NOT_USE`.
- Function-like macros: `EK_LOSE_FRACTIONAL_SECONDS`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh EventKit .build/scaffolds/EventKit
Scripts/check-scaffold.py EventKit
```
