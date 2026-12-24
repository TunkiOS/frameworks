# _AVKit_SwiftUI

The Swift overlay of the `_AVKit_SwiftUI` module, the part of AVKit that
needs SwiftUI: `VideoPlayer`, a view that shows an `AVPlayer` with the
system's playback controls and puts a view of the app's own over the video.
Its declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own. The module also re-exports AVKit, as the SDK's does.

It is compiled as the module `_AVKit_SwiftUI`:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh _AVKit_SwiftUI <output directory>

which writes `libswift_AVKit_SwiftUI.dylib`. The module has no Objective-C
declarations, so `include/` holds an empty header and a module map that give
the build an underlying module to compile over.

How it works:

- `VideoPlayer` builds its body from a private representable view over the
  player and lays the overlay over it, centered.
- On macOS the representable hosts an `AVPlayerView`; on iOS and tvOS it
  hosts an `AVPlayerViewController`. Each update hands the view the current
  player when it has changed.
- The module exists on macOS and iOS (device and simulator), and all four CI
  targets build. The watchOS and tvOS declarations are availability only; the
  player view itself is written for macOS, iOS and tvOS.

`Scripts/check-overlay.sh` against the SDK's `_AVKit_SwiftUI.tbd` reports
nothing missing for the macOS x86_64 build. What this overlay does not do:

- the camera capture event modifiers of newer SDKs are not here.
