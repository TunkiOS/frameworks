# CoreServices

The public C and Objective-C interface of CoreServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 2 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).
- It re-exports AE, CFNetwork, CarbonCore, CoreFoundation, DictionaryServices, FSEvents, LaunchServices, Metadata, OSServices, SearchKit, SharedFileList, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreServices .build/scaffolds/CoreServices
Scripts/check-scaffold.py CoreServices
```
