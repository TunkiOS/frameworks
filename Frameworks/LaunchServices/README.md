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

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh LaunchServices .build/scaffolds/LaunchServices
Scripts/check-scaffold.py LaunchServices
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh LaunchServices
```
