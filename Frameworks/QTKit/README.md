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

- Movies, tracks and media (`QTMovie`, `QTTrack`, `QTMedia`): opening files, addresses and
  memory, playing with sound, editing, chapters, metadata, pictures at any time, and saving
  as QuickTime, MPEG-4, 3GPP, AVI, WAVE and AIFF-C files.
- The movie view (`QTMovieView`): drawing, the controller bar with its buttons, playing,
  selecting and editing with the mouse, keys, menus and pasteboard, undo, bindings and
  archiving, those of nib files from Mac OS X 10.3 to 10.5 too.
- The movie layer (`QTMovieLayer`).
- Export sessions (`QTExportSession`, `QTExportOptions`): the ten ways to export, in the
  background, with progress and cancelling.
- Compression options (`QTCompressionOptions`): what each is and is called, for H.264 and
  sound. Only capture would use them.
- The modernizer (`QTMovieModernizer`), to H.264 and ProRes 422.

The logic is in `QTKitPrivate`, which builds and is tested on Linux.

## The engine

Movies are read, decoded, edited and written by
[Media](https://github.com/PureSwift/Media) (MIT license), a Swift package over
[FFmpeg](https://ffmpeg.org), whose libraries are linked dynamically and not part of this
repository. FFmpeg is under the LGPL 2.1 or later, or the GPL when it is built with the
parts that need it, as Homebrew's is. Whoever ships QTKit with FFmpeg has to follow the
license of the build they ship.

`brew install pkgconf ffmpeg` has what a build needs on macOS. A build for the other
architecture links stubs of the libraries (`Scripts/library-stubs.sh`). On Linux it is the
`libav*-dev`, `libsw*-dev` and `pkg-config` packages. Builds for iOS and Mac Catalyst leave
QTKit out and need none of it.

## What does not

- **Capture** (`QTCapture…`) is declared, and each member stops the program when it is called.
  They are in `Sources/*Placeholders.m`. It is not planned.
- **Exports without a declaration**: 311 symbols and 30 classes that the system's library
  exports but no header declares, in `Sources/Undeclared.m`. The constants have the values
  observed in the system's library on macOS 27. Seven that it leaves without a value are
  nil here too. The functions stop the program, and the classes have their superclass and
  nothing more.

Of movies, these are left out, or are not as they were in QuickTime:

- Still images are not opened, and Flash, sprites, QuickTime VR and other interactive media
  do not play. The delegate is not asked for external movies or to open links.
- Files are always written with their media in them. `QTMovieExportSettings` and
  `QTMovieExportManufacturer`, which are for QuickTime's export components, are ignored.
- Images are added as JPEG, H.264, HEVC or MPEG-4 video. Any other codec asked for becomes
  JPEG.
- Playing backward is silent, and sound always keeps its pitch at other rates.
- The track that chapters are for cannot be chosen.
- A movie that was opened with artwork keeps it only in the MPEG-4 types.
- `QTMoviePlaysAllFramesAttribute`, `QTMovieAutoAlternatesAttribute` and
  `QTMovieIsActiveAttribute` are remembered and change nothing.

Of the movie view, these are left out:

- The buttons for QuickTime VR (back, hot spots, translate and zoom) and the custom button can be
  shown, and do nothing.
- Movies aren't dragged to or from the view.
- The view doesn't take part in text input or accessibility beyond what any `NSView` does.

Of exports and the modernizer:

- There is no encoder for ProRes 4444, so a file whose picture has to be converted to it
  fails with an error. No other format is written in its place.
- The modernizer says that files with old codecs the engine has no decoder for need it
  (Cinepak, Sorenson Video, Animation, Graphics, DV and uncompressed video, IMA 4:1 and
  µ-law sound, and others), and then fails to convert them.
- The compression options for MPEG-4 and Apple Intermediate Codec video are not listed, as
  64-bit programs never had them.

## Choices

Where nothing says what a function does, and the system's no longer answers:

- Sums and differences of times are in units of the first time, and unions and
  intersections of ranges in units of the first range's start.
- Converting a time to another scale rounds to the nearest unit.
- An indefinite time is later than every other, and equal to another indefinite one.
- An archived time is its fields, as big-endian 64-bit integers.
- Addresses on a network are read on a thread of their own, unless the attributes forbid it.
  Files and memory are read before the initializer returns, unless they ask otherwise.
- `movieFileTypes:` lists the files the engine opens, not all those QuickTime did.
- An archived movie is the file it would be saved as.
- What each way to export makes, its size, frame rate, codecs and bit rate, is close to what
  AV Foundation's preset of the same name makes on macOS 27. No picture is made larger.
- An export or a modernizer never replaces a file that is there: that is an error.
- An export is of the movie as it was when its session was made. The delegate is told on the
  main thread, and hears of no progress after a cancel.
- A session exports once. One that is cancelled first never starts, and waiting for one that
  was not started gives an error.
- A modernizer works once, and calls its handler on a thread of its own. It converts only the
  tracks AV Foundation doesn't play, by what it answered for each codec on macOS 27.
- `dataRefData` of a reference to memory is that memory's contents.
- `controllerBarHeight` is 16, and 0 while the bar is hidden.
- An edit needs both the movie and the view to be editable. Only a movie that isn't raises the
  exception. In a view that isn't, edits do nothing.
- `delete:` puts what it deletes on the pasteboard, as its documentation says.
- What is pasted, added or replaced is selected after, and trimming selects nothing.
- `addScaled:` with nothing selected does what `add:` does.
- While the playhead is held the movie stops, and it plays on when it is let go.
- A movie layer made with a movie plays it from its start at once, as its documentation says.
  One that is given a movie with `setMovie:` leaves it as it is.

## Checking

```sh
Scripts/test-qtkit.sh
swift test --filter QTKitPrivateTests
FRAMEWORK_TARGET=x86_64-apple-macos15.0 Scripts/build-implemented-framework.sh QTKit .build/qtkit-x86_64
Scripts/check-framework-exports.sh QTKit .build/qtkit-x86_64/QTKit.framework
```

`test-qtkit.sh` runs the same checks on the system's library, for what that one still
answers. It makes its own movies, and shows nothing on screen. The last command compares the
exported symbols with the SDK's stub: none are missing and none are extra.
