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
  memory, and still images as movies of one picture, playing with sound forward and backward, editing, chapters, metadata, pictures at any time, and saving
  as QuickTime, MPEG-4, 3GPP, AVI, WAVE and AIFF-C files.
- The movie view (`QTMovieView`): drawing, the controller bar with its buttons, playing,
  selecting and editing with the mouse, keys, menus and pasteboard, dragging movies out and
  in, undo, accessibility of the controller bar, bindings and archiving, those of nib files
  from Mac OS X 10.3 to 10.5 too.
- The movie layer (`QTMovieLayer`).
- Export sessions (`QTExportSession`, `QTExportOptions`): the ten ways to export, in the
  background, with progress and cancelling.
- Compression options (`QTCompressionOptions`): what each is and is called, for JPEG,
  H.264, Animation and sound. Recording uses them.
- Capture (`QTCapture…`): cameras and microphones by way of AV Foundation, sessions, their
  connections with volumes and levels, the outputs for pictures and sound, recording to
  movies with pauses, limits and changes of file, the capture view and the capture layer.
- The modernizer (`QTMovieModernizer`), to H.264, ProRes 422 and ProRes 4444, for files with the
  old codecs of QuickTime too, such as Cinepak, Sorenson Video and Animation.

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

- **Exports without a declaration**: 311 symbols and 30 classes that the system's library
  exports but no header declares. What each does was observed in the system's library on
  macOS 27, by calling it, and that is what it does here.
  - The constants have its values. Seven that it leaves without a value are nil here too.
  - The controls for drawing over a movie work: a slider, a timeline, a row of views, a panel,
    buttons and the indicator of a remote control (`Sources/HUD*.swift`). The methods of theirs
    whose names start with an underscore are mostly left out.
  - The rest does nothing, as there: 15 classes that nothing can be made of, a time formatter
    whose texts are all empty, and functions that translate or find nothing
    (`Sources/Undeclared.m`).

Of movies, these are left out, or are not as they were in QuickTime:

- Flash, sprites, QuickTime VR and other interactive media
  do not play.
- The delegate is asked to open links of an HREF track (`movie:linkToURL:`), and no others. Those
  in the text of text tracks and in wired sprites are actions, which the engine doesn't run or
  show. As actions are also all that looks for other movies, `externalMovie:` is never called,
  and the notifications about messages, status, full screen and closing windows, which actions
  and streams cause, are never sent. `movieShouldLoadData:` is declared but not documented, and
  isn't called.
- Media in other files that a movie refers to isn't read. `QTMovieResolveDataRefsAttribute` and
  `QTMovieAskUnresolvedDataRefsAttribute` change nothing.
- Files are always written with their media in them. `QTMovieExportSettings` and
  `QTMovieExportManufacturer`, which are for QuickTime's export components, are ignored.
- Images are added as JPEG, PNG, TIFF, Animation, ProRes, H.264, HEVC or MPEG-4 video. Any other
  codec asked for becomes JPEG.
- The track that chapters are for (`QTMovieChapterTargetTrackAttribute`) cannot be chosen.
- `QTMovieFrameImageHighQuality`, `QTMovieFrameImageInterlaced` and `QTMovieFrameImageSingleField`
  change nothing: pictures are always whole frames of the best quality.
- A movie that was opened with artwork keeps it only in the QuickTime and MPEG-4 types.

Of the movie view, these are left out:

- The buttons for QuickTime VR (back, hot spots, translate and zoom) can be shown, and do nothing.
- So does the custom button. The documentation has one way to hear of its clicks: an action
  filter on the controller that `quickTimeMovieController` returns, which 64-bit programs don't
  have. `menuForEventDelegate:` is for the contextual menu, not for this button.
- The view takes no text input. The class did only in 32-bit programs.

Of exports and the modernizer:

- Converting was tested from Cinepak, Sorenson Video, Animation, Video (`rpza`) and PNG. FFmpeg
  decodes Sorenson Video 3, Graphics, Planar RGB, MACE, QDesign Music and PureVoice too, but
  makes none of them, so there was nothing to test those with.
- The compression options for MPEG-4 and Apple Intermediate Codec video are not listed, as
  64-bit programs never had them.

Of capture:

- Without compression options pictures are recorded uncompressed, always as 8-bit 4:2:2
  (`2vuy`), and sound as 32-bit samples. What a DV camera has already compressed isn't kept so.
- A device that gives pictures and sound in one stream, such as a DV camera, is taken for one
  that gives them side by side. This was never tried with such a device.
- The formats and frame rates of cameras are not changed to suit an output.
- Captured samples have a host time, and no SMPTE time, date or scene changes.
- A program needs `NSCameraUsageDescription` and `NSMicrophoneUsageDescription` in its
  `Info.plist`, as macOS asks of any that captures.

## Choices

Where nothing says what a function does, and the system's no longer answers:

- Sums and differences of times are in units of the first time, and unions and
  intersections of ranges in units of the first range's start.
- Converting a time to another scale rounds to the nearest unit.
- An indefinite time is later than every other, and equal to another indefinite one.
- An archived time is its fields, as big-endian 64-bit integers.
- Addresses on a network are read on a thread of their own, unless the attributes forbid it.
  Files and memory are read before the initializer returns, unless they ask otherwise.
- A still image shows for one second, as nothing says how long it does.
  Saved in a QuickTime file, its picture stays as it is, but for BMP, which such a file has no
  code for and which becomes H.264.
- FFmpeg's messages on standard error are turned off, but for those just before it ends the
  program. That is for the whole program, unless it chose another level itself.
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
- Any view's movie can be dragged out, as copying needs no editing either: the movie's file when
  all of it is dragged and it wasn't edited since, or else a movie of the selection, or of
  everything when nothing is selected. In a folder that becomes a new QuickTime file.
- Only a view that can be edited takes drops, as the documentation of `NSMovieView`, which this
  class replaces, has it. One that can't leaves them to the views behind it. A movie dropped on
  the picture is shown instead of the one there, also as documented for `NSMovieView`. One dropped
  on the line of the controller bar is put into the movie there and selected, if that movie
  can be edited. Both can be undone. A movie isn't dropped on its own picture, nor one from a
  network on the line.
- When the view's movie is bound to something, a drop changes that too.
- To assistive programs the view is a group with a button or a slider for each part of the bar.
  The timeline's value is in seconds, and moves by a twentieth of the movie, and the volume by a
  tenth. They are told of changes a user or a program makes, and not of each picture that plays.
- An inactive movie keeps its rate, and its time stands still until it is active again.
- With `QTMoviePlaysAllFramesAttribute` a movie falls behind rather than leaving out a picture,
  and plays no sound, as the scripting guide says of the plug-in's setting.
- Of alternate tracks the one in the first of the user's languages is enabled, then the one of the
  highest quality, when a movie is opened or `QTMovieAutoAlternatesAttribute` is turned on. When
  there are none of those languages one of the enabled tracks stays. A group with no enabled track
  is left so.
- A click on the picture opens the HREF track's link for that time, if there is one. A link that
  opens by itself does so as the movie plays to it. As since QuickTime 7.1.5, a movie on this
  computer opens only what is on it, and one from a network only what is on a network. A link that
  the delegate doesn't open isn't opened: a movie doesn't start other programs.
- When attributes name several places to open a movie from, a file goes before an address, then a
  data reference, a pasteboard and data.
- A movie layer made with a movie plays it from its start at once, as its documentation says.
  One that is given a movie with `setMovie:` leaves it as it is.

Of the controls no header declares:

- They have the sizes and places of the system's, and pictures of our own.
- The indicator of a remote control shows its chapter's name, the time its formatter makes and
  where that is in the movie. How it looks is all ours, as is a pop-up button.
- `QTUIDraw`, `QTUIHitTest` and `QTUICopyMeasurements` draw, hit and measure nothing when their
  options don't name a control. The system's stop the program.
- A timeline can be archived. The system's fails to.

Of capture:

- Opening a camera or a microphone that the user was never asked about has macOS ask, and
  succeeds at once. Until the answer, pictures are black and sound is silent, as AV
  Foundation has it. Once the user refused, `open:` fails with `QTErrorUnknown`, and the
  underlying error is AV Foundation's.
- Sound from several devices is mixed at the rate and with the channels of the first. A device
  that falls half a second behind isn't waited for.
- Channels that aren't enabled stay in the sound, silent. Silence is -160 decibels, and peaks
  are held for a second.
- The output of a view or a layer is not among its session's `outputs`.
- A change of a connection's format is told on the main thread, and a session's runtime errors
  too.
- A file ends when its session is stopped, without an error, and when the session's inputs or
  outputs change, with `QTErrorSessionConfigurationChanged`.
- Streams that bring nothing for a second aren't waited for: what they bring later isn't in the
  file if it was begun without them.
- A file is ended while there are still 100 MB free on its disk.
- When more than 30 pictures wait to be recorded, those that come are dropped.
- A capture view is black around its pictures and keeps their shape at first, as in the nib
  files of Apple's samples.
- An archived device is found again only if it was connected since the program started.

## Checking

```sh
Scripts/test-qtkit.sh
swift test --filter QTKitPrivateTests
FRAMEWORK_TARGET=x86_64-apple-macos15.0 Scripts/build-implemented-framework.sh QTKit .build/qtkit-x86_64
Scripts/check-framework-exports.sh QTKit .build/qtkit-x86_64/QTKit.framework
```

`test-qtkit.sh` runs some of the same checks on the system's library, for what that one still
answers. It makes its own movies, and shows nothing on screen. Capture is tested with a device
made up in the tests: real ones are listed, and never opened. The last command compares the
exported symbols with the SDK's stub: none are missing and none are extra.
