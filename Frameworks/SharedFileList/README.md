# SharedFileList

The public C and Objective-C interface of SharedFileList for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 2 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 22 functions (`Sources/Placeholders.m`).
- 15 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `kLSSharedFileListItemBeforeFirst`, `kLSSharedFileListItemLast`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SharedFileList .build/scaffolds/SharedFileList
Scripts/check-scaffold.py SharedFileList
```
