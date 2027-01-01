# OpenScripting

The public C and Objective-C interface of OpenScripting for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 9 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 69 functions (`Sources/Placeholders.m`).

## What is not

- Function-like macros: `DisposeOSAActiveUPP`, `DisposeOSACreateAppleEventUPP`, `DisposeOSASendUPP`, `InvokeOSAActiveUPP`, `InvokeOSACreateAppleEventUPP`, `InvokeOSASendUPP`, `NewOSAActiveUPP`, `NewOSACreateAppleEventUPP`, `NewOSASendUPP`.
- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Sources32` is built into `libOpenScripting.so` for 32-bit i386 and ppc Linux
(`Scripts/build-openscripting-32.sh`), for Carbon programs of those
processors. There is no scripting component there, so no component instance
a program passes is one: the 77 calls of `OSA.h`, `OSAGeneric.h`,
`AppleScript.h` and `ASDebugging.h` that take one answer
`badComponentInstance`, which the Open Scripting Architecture's reference
lists among its result codes. A call that gives a script ID, a descriptor or
a reference back clears it first (a script ID that is also given in is left
as it was). The three universal procedure pointers are their procedures.

That every call answers `badComponentInstance`, and the clearing, are our own
choice for a machine with no scripting component.

Not written: `OSAGetStorageType`, `OSAAddStorageType` and
`OSARemoveStorageType` of `OSAComp.h`, which read and change a script's
trailer, whose layout isn't documented.

`Tests/Load32.c` finds all 86 exports and calls a range of them;
`Scripts/test-openscripting-32.sh` runs it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OpenScripting .build/scaffolds/OpenScripting
Scripts/check-scaffold.py OpenScripting
```
