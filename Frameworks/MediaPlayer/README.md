# MediaPlayer

What a program is playing, shown in the system's media controls, and the media keys and other remote commands that control it.
On iOS, also the movie and music players.

## Layout

- `include/MediaPlayer`: the declarations the SDK fixes.
- `Private/Sources/MediaPlayerPrivate`: what the controls show, which command a media key means, the sizes that artwork is
  asked for, and the course of a movie in a player. It builds on Linux.
- `Sources`: the classes, in Objective-C. `Bridge.swift` connects them to the private module, and `Platform.swift` to the
  platform library's desktop extension.

## Behavior

- `MPNowPlayingInfoCenter` shows the title, the artist, the duration and the position. Whether it plays is the
  `playbackState`, or the rate if the program sets no state.
- Media keys are heard on the main thread, from when a program adds the first target. The play key sends
  `togglePlayPauseCommand` if that is enabled and has a target, and otherwise `playCommand` or `pauseCommand`, whichever
  changes something. The keys for the next and the previous track, and for stopping, send those commands.
- `MPVolumeView` shows a slider that a program can lay out and give images. It doesn't change the volume, and as the sound has nowhere
  else to go, its route button never appears.
- `MPMoviePlayerController` plays through AVFoundation, and says when a movie finished and why.

## Not implemented

- Artwork, language options, ratings and other information in the system's controls, and the commands that no media key means:
  they can be set, but the platform has nothing to show or to send them.
- `MPNowPlayingInfoLanguageOption` is never one of the automatic options.
- On iOS: the music library with its queries, items and playlists, the queue descriptors, `MPNowPlayingSession`,
  `MPPlayableContentManager`, `MPMediaPickerController`, and the additions to `AVPlayerItem` and
  `NSUserActivity`. The music player has nothing to play. A movie player has no controls over the picture, no timed metadata,
  no logs and no thumbnails in the background, and leaves its view where it is when it should fill the screen.
- Exports that no public header declares, and the Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MediaPlayer
Scripts/test-implemented-framework.sh MediaPlayer
swift test --filter MediaPlayerPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MediaPlayer .build/scaffolds/MediaPlayer
Scripts/check-scaffold.py MediaPlayer
```
