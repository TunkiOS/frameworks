# OSAKit

The public C and Objective-C interface of OSAKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 6 headers, with the declarations the SDK fixes.
- Placeholders for 5 classes and 0 functions (`Sources/Placeholders.m`).
- 19 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- 13 classes that no public header declares, which old AppleScript Studio plug-ins link to
  (`Sources/Undeclared.m`). They have their names and superclasses, and do nothing.

## What is not

- An AppleScript engine.
- The other exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OSAKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh OSAKit .build/scaffolds/OSAKit
Scripts/check-scaffold.py OSAKit
```
