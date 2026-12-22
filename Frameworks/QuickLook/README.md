# QuickLook

Thumbnails of pictures.

## Layout

- `include/QuickLook`: the declarations the SDK fixes.
- `Private/Sources/QuickLookPrivate`: how large a thumbnail is. It builds on Linux.
- `Sources`: the functions, in Objective-C, over ImageIO. `Bridge.swift` connects them to the private module.

## Behavior

- A file that ImageIO reads is its own thumbnail. It is upright, fits into the size that is asked for times the scale factor,
  and is never enlarged.
- `QLThumbnailCreate` makes the image when it is asked for, and `QLThumbnailDispatchAsync` makes it in the background.

## Not implemented

- Other documents have no thumbnail, where macOS makes one with a generator or shows an icon.
- `kQLThumbnailOptionIconModeKey` adds no frame: the thumbnail is the plain picture.
- Generators aren't loaded, so that nothing makes a `QLThumbnailRequestRef` or a `QLPreviewRequestRef`. The functions for them
  are there and do nothing.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh QuickLook
swift test --filter QuickLookPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh QuickLook .build/scaffolds/QuickLook
Scripts/check-scaffold.py QuickLook
```
