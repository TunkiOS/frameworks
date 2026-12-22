# PhotosUI

The public C and Objective-C interface of PhotosUI for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 15 headers, with the declarations the SDK fixes.
- Placeholders for 24 classes and 0 functions (`Sources/Placeholders.m`).
- 10 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Constants whose value could not be read here: `PHPhotosUIErrorDomain`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh PhotosUI .build/scaffolds/PhotosUI
Scripts/check-scaffold.py PhotosUI
```
