# AVFoundation

[AVFoundation](https://developer.apple.com/documentation/avfoundation): assets and what is known about them, players, compositions,
reading, writing and exporting movies, still pictures, renderers for samples, and the interface of cameras.

## Layout

- `include/AVFoundation`: the declarations the SDK fixes, and the names that Swift has for some of them (`AVFoundation.apinotes`).
- `Private/Sources/AVFoundationPrivate`: everything that needs no Objective-C: movie files, edits, reading and making samples,
  playing, export plans, pictures, and the names of metadata. It builds on Linux. Files and codecs go through
  [Media](https://github.com/PureSwift/Media), which uses FFmpeg's libraries.
- `Sources`: the classes, which are thin, and Swift files between them and the private module. `Placeholders.m` has the classes that
  aren't written yet: using one stops the program.
- Sound goes to the platform layer's audio extension. Without a platform library a player still plays, but isn't heard.

## Behavior

The public tests say the same of this framework and of Apple's on macOS 27: times, assets and tracks, loading with a delegate,
metadata, selections, compositions, readers, writers, exports, still pictures, players, queues, loopers, layers, renderers with
their synchronizer, and capture sessions without devices.

These are different:

- A track that is written can have a multiple of the time scale that was asked for. The times are the same.
- Encoders make one pass.
- Seeking goes to the exact time, whatever the tolerance.
- The pitch of a sample buffer renderer follows the rate, and a synchronizer starts at once.
- A change of volume over time is heard while playing only if one track is heard.

## Not implemented

- Everything in `Placeholders.m`: video compositions, `AVMovie`, captions, content keys, coordinated playback, metrics, sample
  cursors, variants of streams, metadata objects, depth data, output settings assistants, and the adaptors for metadata
  and captions.
- Downloads of media to play later: `AVAssetDownloadURLSession` can be made, and gives no tasks.
- Cameras, microphones and recordings of the screen. There are no devices, so a session runs empty and nothing connects.
- Protected media, and the variants of HTTP live streams.
- Subtitles aren't drawn, and outputs for text and metadata get nothing.
- Files written in segments for a delegate, and the presets for two eyes (MV-HEVC).
- `playbackCoordinator` and `integratedTimeline` are nil.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AVFoundation
swift test --filter AVFoundationPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AVFoundation .build/scaffolds/AVFoundation
Scripts/check-scaffold.py AVFoundation
```

The public tests use a platform library of their own, `Tests/MockPlatform.c`. It needs the platform layer's headers, in
`../tunki-platform/include` or where `TKP_INCLUDE` says.
