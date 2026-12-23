# ImageCaptureCore

A clean-room implementation of the ImageCaptureCore framework for 64-bit macOS and iOS: browsing for cameras, sessions with
them, and reading, saving and deleting their files. The headers are in `include/ImageCaptureCore`.

## ImageCaptureCorePrivate

The logic is in `Private`, a Swift module that builds on Linux too: the cameras attached, their catalogs, sessions,
downloads and types of files, and `CameraLibrary`, the protocol for the part of the system that talks to cameras.
`Sources/Bridge.swift` gives it to the classes, which are in Objective-C: the browser and the items have initializers
and instance variables that Swift can't implement.

The cameras are those of `VolumeLibrary`: the cards and cameras that are mounted as volumes, which have a `DCIM` folder
at the top. They are looked for once a second while a browser searches. **Cameras that speak the Picture Transfer
Protocol aren't found**, as the platform layer has no access to USB devices. A library for them would conform to
`CameraLibrary`.

## What is here

- `ICDeviceBrowser`, with the messages for devices that are there, that come and that go.
- `ICDevice` and `ICCameraDevice`: sessions, contents, ejecting, and files' downloads, reads and deletions, by
  delegates, selectors and blocks.
- `ICCameraItem`, `ICCameraFolder` and `ICCameraFile`, with names, types, sizes and dates.

## What is not

- Only the `DCIM` folder of a volume is listed.
- Pictures aren't decoded: there are no thumbnails, metadata, dimensions or durations, and requests for them fail with the
  documented errors. There are no fingerprints either, as how they are made isn't documented.
- A download or deletion that began can't be canceled, and only its end is reported.
- Taking pictures, tethering, uploads, messages and PTP commands fail with an error. The clock isn't set.
- Scanners: none is ever found, and their classes are placeholders that stop the program (`Sources/Placeholders.m`).
- iOS: it is only known to build. The user isn't asked for permission, and requests for it are answered with yes. Files have no
  URL of their own.
- Function-like macros: `IC_AVAILABLE`, `IC_DEPRECATED`, `IC_DEPRECATED_WITH_REPLACEMENT`, `IC_UNAVAILABLE`, `SuppressPerformSelectorLeakWarning`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ImageCaptureCore .build/scaffolds/ImageCaptureCore
swift test --filter ImageCaptureCorePrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh ImageCaptureCore
Scripts/check-scaffold.py ImageCaptureCore
FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh ImageCaptureCore .build/ios
```
