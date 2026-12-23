# CarbonCore

The public C and Objective-C interface of CarbonCore for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 48 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 841 functions (`Sources/Placeholders.m`).
- 11 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `LongDoubleToSInt64`, `LongDoubleToUInt64`, `S32Set`, `S64Add`, `S64And`, `S64BitwiseAnd`, `S64BitwiseEor`, `S64BitwiseNot`, `S64BitwiseOr`, `S64Compare`, `S64Div`, `S64Divide` and 44 more.
- Function-like macros: `ATTASKLEVEL0`, `CALL_EIGHT_PARAMETER_UPP`, `CALL_ELEVEN_PARAMETER_UPP`, `CALL_FIVE_PARAMETER_UPP`, `CALL_FOUR_PARAMETER_UPP`, `CALL_NINE_PARAMETER_UPP`, `CALL_ONE_PARAMETER_UPP`, `CALL_SEVEN_PARAMETER_UPP`, `CALL_SIX_PARAMETER_UPP`, `CALL_TEN_PARAMETER_UPP`, `CALL_THIRTEEN_PARAMETER_UPP`, `CALL_THREE_PARAMETER_UPP` and 239 more.
- Exports that no public header declares, and any Swift interface.

## The 32-bit library for Linux

`Scripts/build-carboncore-32.sh` builds a 32-bit CarbonCore for i386 and ppc Linux,
`libCarbonCore.so`, after `Scripts/build-hitoolbox-32-swift.sh` in the same directory.
Its code is the Swift of `Sources32`, which exports C functions over `CarbonCorePrivate`,
and the placeholders of `Sources32/Placeholders.c` for every other export of the 32-bit
library (`Scripts/carboncore-placeholders.py`, from the i386 list of a 10.13 or earlier
SDK's `CarbonCore.tbd`). `Scripts/test-carboncore-32.sh` runs `Tests/Load32.c` against
it under qemu.

- **Memory Manager** (31 functions): handles are master pointers to blocks in the
  process's memory; blocks move only when `SetHandleSize` grows an unlocked one, and
  are never purged. Pointers can shrink but not grow. Handles another library made,
  such as QuickDraw's regions, are left alone by `HLock` and the like.
- **Resource Manager** (30 functions): `GetResource` and its kin read resources through
  Graphite's resource files. A resource is one handle until it is released, detached or
  its file closes. The program's own resources are its bundle's, the shared file named
  for the executable and the localized one, opened as one map the first time any is
  asked for.
- Not written yet: opening resource files by `FSRef`, `FSSpec` or path
  (`FSOpenResFile`, `HOpenResFile` and the rest), writing resources, and the rest of
  CarbonCore.

The package (`Package.swift`) adds `CarbonCorePrivate` on every platform, with its tests,
and the `CarbonCore` target of `Sources32` off Apple platforms. It depends on Graphite's
`GraphiteCore`, `GraphiteFiles` and `GraphiteResources`, or its shared Toolbox library
under `FRAMEWORKS_SHARED_GRAPHITE`.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CarbonCore .build/scaffolds/CarbonCore
Scripts/check-scaffold.py CarbonCore
```
