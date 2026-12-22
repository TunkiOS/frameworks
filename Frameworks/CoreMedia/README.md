# CoreMedia

The public C and Objective-C interface of CoreMedia for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 21 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 368 functions (`Sources/Placeholders.m`).
- 380 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `CMTagCategoryEqualToTagCategory`, `CMTagCategoryValueEqualToValue`, `CMTagGetCategory`, `CMTagGetValue`, `CMTagHasCategory`, `CMTagIsValid`, `CMTimebaseCopyMaster`, `CMTimebaseCopyMasterClock`, `CMTimebaseCopyMasterTimebase`, `CMTimebaseCopyUltimateMasterClock`, `CMTimebaseCreateWithMasterClock`, `CMTimebaseCreateWithMasterTimebase` and 2 more.
- Function-like macros: `CMClosedCaptionFormatDescriptionGetFormatType`, `CMMuxedFormatDescriptionGetStreamType`, `CMSimpleQueueGetFullness`, `CMSubtitleFormatDescriptionGetFormatType`, `CMTAG_IS_INVALID`, `CMTAG_IS_VALID`, `CMTIMEMAPPING_IS_EMPTY`, `CMTIMEMAPPING_IS_INVALID`, `CMTIMEMAPPING_IS_VALID`, `CMTIMERANGE_IS_EMPTY`, `CMTIMERANGE_IS_INDEFINITE`, `CMTIMERANGE_IS_INVALID` and 14 more.
- Constants whose value could not be read here: `kCMSampleAttachmentKey_SMPTE_ST_2094_50Data`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreMedia .build/scaffolds/CoreMedia
Scripts/check-scaffold.py CoreMedia
```
