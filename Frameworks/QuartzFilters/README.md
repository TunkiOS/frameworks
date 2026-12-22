# QuartzFilters

The public C and Objective-C interface of QuartzFilters for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 3 headers, with the declarations the SDK fixes.
- Placeholders for 3 classes and 0 functions (`Sources/Placeholders.m`).
- 8 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject quartzFilterManager:didAddFilter:]`, `-[NSObject quartzFilterManager:didModifyFilter:]`, `-[NSObject quartzFilterManager:didRemoveFilter:]`, `-[NSObject quartzFilterManager:didSelectFilter:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QuartzFilters .build/scaffolds/QuartzFilters
Scripts/check-scaffold.py QuartzFilters
```
