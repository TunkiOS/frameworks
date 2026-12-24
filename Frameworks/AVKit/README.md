# AVKit

The public Objective-C interface of AVKit for 64-bit macOS, and the parts of iOS's and Mac Catalyst's that show players. What plays is
AVFoundation's: these are views and controllers over its players and layers.

## What is here

- `AVPlayerView` (macOS) and `AVPlayerViewController` (iOS, Mac Catalyst): the video, and a bar to play, pause, seek and step frames with.
  The space bar plays and pauses on macOS. Speeds, zooming, and a view for the program's own views above the video.
- `AVPlaybackSpeed`, with the usual speeds.
- `AVRoutePickerView`: the button. There is nowhere else for sound and video to go, so its list ends as soon as it begins.
- `AVPictureInPictureController`: `isPictureInPictureSupported` is NO, and starting it fails, which the delegate is told.
- `AVCaptureView`: what a capture session sees.
- `AVLegibleMediaOptionsMenuController`: a menu of the subtitles of what plays.
- What controls for playing are told (`AVPlaybackUserInterfaceControllable` and its values; iOS, Mac Catalyst): segments of the timeline,
  sound and subtitles to choose from, positions, artwork and metadata.

## What is not

- Buttons for sharing, the full screen and actions, trimming, chapters, timecodes, looking things up in the picture, dynamic range, and
  telling the system what plays: the settings are only kept.
- Styles of subtitles, and controls to record with. `AVCaptureView` makes no session of its own: it has none until one is set.
- iOS's other classes: camera buttons (`AVCaptureEventInteraction`), `AVInputPickerInteraction`, breaks, and the additions to
  `AVPlayerItem`. `AVPlayerViewController`'s declarations for tvOS and visionOS.
- Function-like macros, such as `AVKIT_ONLY_API_AVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AVKit
Scripts/test-implemented-framework.sh AVKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AVKit .build/scaffolds/AVKit
Scripts/check-scaffold.py AVKit
```

The tests show no window and play nothing.
