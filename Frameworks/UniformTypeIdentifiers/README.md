# UniformTypeIdentifiers

The public C and Objective-C interface of UniformTypeIdentifiers for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 7 headers, with the declarations the SDK fixes.
- Placeholders for 1 class and 0 functions (`Sources/Placeholders.m`).
- 143 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `UTType3DContent`, `UTTypeAHAP`, `UTTypeAIFF`, `UTTypeARReferenceObject`, `UTTypeAVI`, `UTTypeAliasFile`, `UTTypeAppleArchive`, `UTTypeAppleProtectedMPEG4Audio`, `UTTypeAppleProtectedMPEG4Video`, `UTTypeAppleScript`, `UTTypeApplication`, `UTTypeApplicationBundle` and 129 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh UniformTypeIdentifiers .build/scaffolds/UniformTypeIdentifiers
Scripts/check-scaffold.py UniformTypeIdentifiers
```
