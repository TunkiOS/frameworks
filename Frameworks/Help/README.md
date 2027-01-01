# Help

The public C and Objective-C interface of Help for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 2 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 6 functions (`Sources/Placeholders.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## The 32-bit Linux library

`Sources32` is built into `libHelp.so` for 32-bit i386 and ppc Linux
(`Scripts/build-help-32.sh`), for Carbon programs of those processors. There
is no Help Viewer there, so the five calls of `AppleHelp.h`
(`AHRegisterHelpBook`, `AHGotoPage`, `AHSearch`, `AHLookupAnchor`,
`AHGotoMainTOC`) answer `kAHInternalErr`, that what was asked couldn't be
done. A call given nothing to show answers `paramErr`: no bundle, neither a
book nor a path, no query, no anchor.

`kAHInternalErr` with no viewer, and the `paramErr` checks, are our own
choice.

`Tests/Load32.c` calls each; `Scripts/test-help-32.sh` runs it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Help .build/scaffolds/Help
Scripts/check-scaffold.py Help
```
