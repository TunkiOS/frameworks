# LaunchServices

The public C interface of LaunchServices for 64-bit macOS, and a few of its private classes. Only the classes have behavior:
every function stops the program when it is called.

## What is here

- 10 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 77 functions (`Sources/Placeholders.m`).
- 163 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- `LSApplicationWorkspace` and `_LSOpenConfiguration` (`Sources/Workspace.m`), which open links with the program that the system picks, through the
  platform library's desktop. Without one, no program is found. The only program that is known to be installed is the running one.
- `UTTypeRecord` (`Sources/TypeRecord.m`), which knows the types that `UTCoreTypes.h` names and those that the program itself declares.

The classes have headers of their own, written for this project, that `LaunchServices.h` leaves out. Their names and types are the ones the
Objective-C runtime lists on macOS 27.0.

## What is not

- Function-like macros: `CS_SWIFT_UNAVAILABLE`.
- Other private classes, functions and constants, and any Swift interface.

## 32-bit Linux

`Sources32` is a separate library, `libLaunchServices.so`, for 32-bit i386 and ppc Linux, with eleven of the calls `LSInfo.h` had in
Mac OS X 10.3 and two of `UTType.h`'s (`Scripts/build-launchservices-32.sh`):

- `LSGetExtensionInfo`, over `FileNameExtension` of Graphite's GraphiteFiles. The extension follows the name's last period. What
  comes before the period can't be empty, `.` or `..`, and what comes after can't be empty or hold a space or a slash. The reference
  says only that an extension has no spaces; the rest is what the call answers on macOS 27.0.1, as is `paramErr` for no name buffer.
- `LSInit` and `LSTerm`, which the reference says do nothing.
- The searches for an application: `LSGetApplicationForItem`, `LSGetApplicationForInfo`, `LSGetApplicationForURL`,
  `LSCopyApplicationForMIMEType` and `LSFindApplicationForInfo` answer `kLSApplicationNotFoundErr`, and
  `LSCopyApplicationURLsForURL` gives no array, because there is no database of applications here. What would name the application
  is cleared.
- `LSCanRefAcceptItem` and `LSCanURLAcceptURL` say the target doesn't accept the item.
- `UTCreateStringForOSType` and `UTGetOSTypeFromString`, over `FourCharCode`'s tag string in Graphite's GraphiteCore. A type is
  its four MacRoman characters, zero bytes included, and zero is an empty string; a string gives the type of its first four
  characters, padded with zero bytes, or zero when one has no MacRoman byte. That is what the two answer on macOS 27.0.1. Zero for no
  string, or for an object that isn't a string, is our own choice.

That a missing item, URL or MIME type is `paramErr`, that the outputs are cleared, and that nothing accepts an item, are our own
choice. The rest of `LSInfo.h` and `UTType.h`, and `LSOpen.h`, aren't written for this library.

`Scripts/test-launchservices-32.sh` runs `Tests/Load32.c` against it under qemu.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh LaunchServices .build/scaffolds/LaunchServices
Scripts/check-scaffold.py LaunchServices
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh LaunchServices
```
