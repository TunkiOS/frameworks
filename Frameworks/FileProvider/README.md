# FileProvider

The public C and Objective-C interface of FileProvider for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 18 headers, with the declarations the SDK fixes.
- Placeholders for 8 classes and 0 functions (`Sources/Placeholders.m`).
- 13 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `NSFileProviderInitialPageSortedByDate`, `NSFileProviderInitialPageSortedByName`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh FileProvider .build/scaffolds/FileProvider
Scripts/check-scaffold.py FileProvider
```
