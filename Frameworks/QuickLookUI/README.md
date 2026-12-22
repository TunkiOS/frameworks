# QuickLookUI

The public C and Objective-C interface of QuickLookUI for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 8 headers, with the declarations the SDK fixes.
- Placeholders for 6 classes and 0 functions (`Sources/Placeholders.m`).
- It re-exports QuickLook, as the system's does.

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject acceptsPreviewPanelControl:]`, `-[NSObject beginPreviewPanelControl:]`, `-[NSObject endPreviewPanelControl:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QuickLookUI .build/scaffolds/QuickLookUI
Scripts/check-scaffold.py QuickLookUI
```
