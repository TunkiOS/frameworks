# MusicKit

The Swift overlay of the `MusicKit` module: `MusicAuthorization` and its
`Status` (`notDetermined`, `denied`, `restricted`, `authorized`). Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own. There is no Apple Music service behind it: the current
status is always `denied`, and requesting access answers `denied` too.

It is compiled as the module `MusicKit` over the SDK's framework:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh MusicKit <output directory>

which writes `libswiftMusicKit.dylib`, installed as
`/usr/lib/swift/libswiftMusicKit.dylib`.

What it still lacks: everything else MusicKit declares (catalog requests,
the library, playback, subscriptions and the music items); only the
authorization API is here.

`Scripts/check-overlay.sh` against the SDK's `MusicKit.tbd` reports about
17,800 exported symbols missing: the framework is large and only the
authorization API is here. `include/module.modulemap` declares an empty
`MusicKit` Clang module, because the SDK's framework is Swift-only and the
build script compiles every overlay over an underlying module of its name.
It builds for all four targets: macOS on x86_64 and arm64, iOS on arm64,
and the iOS simulator on x86_64.
