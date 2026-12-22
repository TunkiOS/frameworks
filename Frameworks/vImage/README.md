# vImage

The public C and Objective-C interface of vImage for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 12 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 586 functions (`Sources/Placeholders.m`).
- 5 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `CF_BRIDGED_TYPE`, `VIMAGE_CHOICE_ENUM`, `VIMAGE_ENUM_AVAILABLE_STARTING`, `VIMAGE_NON_NULL`, `VIMAGE_OPTIONS_ENUM`, `vImageClipToAlpha_BGRA8888`, `vImageClipToAlpha_BGRAFFFF`, `vImageConvert_BGR888toBGRA8888`, `vImageConvert_BGR888toRGBA8888`, `vImageConvert_BGRA5551toBGRA8888`, `vImageConvert_BGRA8888toBGR888`, `vImageConvert_BGRA8888toBGRA5551` and 30 more.
- Constants whose value could not be read here: `kvImageDecodeArray_16Q12Format`, `kvImage_ARGBToYpCbCrMatrix_ITU_R_601_4`, `kvImage_ARGBToYpCbCrMatrix_ITU_R_709_2`, `kvImage_YpCbCrToARGBMatrix_ITU_R_601_4`, `kvImage_YpCbCrToARGBMatrix_ITU_R_709_2`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh vImage .build/scaffolds/vImage
Scripts/check-scaffold.py vImage
```
