# AppleScriptKit

The public C and Objective-C interface of AppleScriptKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 1 class and 0 functions (`Sources/Placeholders.m`).
- 9 classes that no public header declares, which old AppleScript Studio plug-ins link to
  (`Sources/Undeclared.m`). They have their names and superclasses, and do nothing.

## What is not

- An AppleScript engine.
- The other exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AppleScriptKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AppleScriptKit .build/scaffolds/AppleScriptKit
Scripts/check-scaffold.py AppleScriptKit
```
