# ImageIO

The public C and Objective-C interface of ImageIO for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 7 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 58 functions (`Sources/Placeholders.m`).
- 752 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `GET_IMAGEIO_AVAIL_BUT_DEPR_MACRO`, `GET_IMAGEIO_AVAIL_MACRO`, `IIO_BRIDGED_TYPE`, `IMAGEIO_AVAILABLE_BUT_DEPRECATED`, `IMAGEIO_AVAILABLE_BUT_DEPRECATED1`, `IMAGEIO_AVAILABLE_BUT_DEPRECATED2`, `IMAGEIO_AVAILABLE_BUT_DEPRECATED3`, `IMAGEIO_AVAILABLE_BUT_DEPRECATED4`, `IMAGEIO_AVAILABLE_BUT_DEPRECATED5`, `IMAGEIO_AVAILABLE_STARTING`, `IMAGEIO_AVAILABLE_STARTING1`, `IMAGEIO_AVAILABLE_STARTING2` and 2 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ImageIO .build/scaffolds/ImageIO
Scripts/check-scaffold.py ImageIO
```
