# QTKit

QTKit is the Cocoa framework of QuickTime: opening, playing, editing, exporting and
capturing movies. macOS still has the library, for x86_64 only, but the SDK no longer has
its headers. This one is built for x86_64 and arm64, with headers of its own.

## What works

- Times and time ranges: the functions of `QTTime.h` and `QTTimeRange.h`, and their
  `NSValue` and `NSCoder` additions, for SMPTE times too.
- Data references (`QTDataReference`) to files, URLs and memory. A file that exists has an
  alias record. One that does not exist yet is referred to by its URL.
- Format descriptions and sample buffers (`QTFormatDescription`, `QTSampleBuffer`), over
  Core Media.
- Metadata items (`QTMetadataItem`), their keys and their type conversions.
- Four-character codes (`QTUtilities.h`).
- Every exported constant.

The logic is in `QTKitPrivate`, which builds and is tested on Linux.

## What does not

- **Movies, tracks and media, the movie view and layer, and export** are declared, and each
  member stops the program when it is called. They are in `Sources/*Placeholders.m`.
- **Capture** (`QTCapture…`) is the same, and is not planned.
- **Exports without a declaration**: 311 symbols and 30 classes that the system's library
  exports but no header declares, in `Sources/Undeclared.m`. The constants have the values
  observed in the system's library on macOS 27. Seven that it leaves without a value are
  nil here too. The functions stop the program, and the classes have their superclass and
  nothing more.

## Choices

Where nothing says what a function does, and the system's no longer answers:

- Sums and differences of times are in units of the first time, and unions and
  intersections of ranges in units of the first range's start.
- Converting a time to another scale rounds to the nearest unit.
- An indefinite time is later than every other, and equal to another indefinite one.
- An archived time is its fields, as big-endian 64-bit integers.
- `dataRefData` of a reference to memory is that memory's contents.

## Checking

```sh
Scripts/test-qtkit.sh
swift test --filter QTKitPrivateTests
FRAMEWORK_TARGET=x86_64-apple-macos15.0 Scripts/build-implemented-framework.sh QTKit .build/qtkit-x86_64
Scripts/check-framework-exports.sh QTKit .build/qtkit-x86_64/QTKit.framework
```

`test-qtkit.sh` runs the same checks on the system's library, for what that one still
answers. The last command compares the exported symbols with the SDK's stub: none are
missing and none are extra.
