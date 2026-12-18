# MediaPlayer

The Swift overlay of the `MediaPlayer` module: what the library itself
holds, `MPMusicPlayerPlayParameters`' conformance to `Codable`. The rest of
MediaPlayer's Swift API lives in the framework. The declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own, written from the
documented behavior of play parameters and checked through the public API.

It is compiled as the module `MediaPlayer` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh MediaPlayer <output directory>

which writes `libswiftMediaPlayer.dylib`, installed as
`/usr/lib/swift/libswiftMediaPlayer.dylib`.

How it works:

- Play parameters are coded as their dictionary: each key with its string,
  Boolean or number value (a number as an integer, or as a double when it
  is one).
- Decoding makes the parameters from the same dictionary, and stops the
  program when the framework refuses it, as the initializer can't fail.

Platforms: the conformance is unavailable on macOS and watchOS, so the
overlay builds there as an empty module (the macOS SDK ships no
`libswiftMediaPlayer.tbd`); it carries the code on iOS and tvOS.

`Scripts/check-overlay.sh` finds nothing missing against the iOS
simulator SDK's `libswiftMediaPlayer.tbd`.
