# MusicKit

The Swift overlay of the `MusicKit` module: `MusicAuthorization` and its
`Status`, `MusicSubscription`, the music items `Album`, `Playlist` and
`Station` with `MusicItemID`, `PlayParameters` and the `MusicItem` and
`PlayableMusicItem` protocols, and the player: `MusicPlayer` with its
`Queue`, `Queue.Entry`, `State` and modes, and `ApplicationMusicPlayer`.
Its declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own.

It is compiled as the module `MusicKit` over the SDK's framework:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh MusicKit <output directory>

which writes `libswiftMusicKit.dylib`, installed as
`/usr/lib/swift/libswiftMusicKit.dylib`. It builds for all four targets:
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0`
and `x86_64-apple-ios18.0-simulator`.

## The provider

There is no Apple Music service in the overlay itself. A library loaded in
the process may answer for it by exporting the C functions below; the
overlay looks each one up by name in every image of the process
(`dlsym(RTLD_DEFAULT, name)`) when it needs it. Each function that is
missing answers as if Apple Music were not there: access is `denied` (and
requesting it answers `denied` at once), the subscription can do nothing,
the player is stopped at time 0, commands do nothing, and starting a queue
throws.

    // Authorization: 0 not determined, 1 denied, 2 restricted,
    // 3 authorized; any other number reads as denied.
    int32_t musickit_provider_authorization_status(void);
    // Whether the signed-in user's subscription plays the catalog.
    bool musickit_provider_can_play_catalog(void);
    // Asks the user for access. Calls done exactly once, on any thread,
    // with the resulting status and the context it was given.
    void musickit_provider_request_authorization(
        void (*done)(int32_t status, void *context), void *context);

    // Starts playing a container of the catalog by its identifier:
    // kind 1 album, 2 playlist, 3 station. Returns whether it started.
    bool musickit_provider_play_container(int32_t kind, const char *identifier);
    // 0 stopped, 1 playing, 2 paused; any other number reads as stopped.
    int32_t musickit_provider_playback_state(void);
    // The position in what is playing, in milliseconds.
    int64_t musickit_provider_position(void);
    // Transport commands.
    void musickit_provider_play(void);
    void musickit_provider_pause(void);
    void musickit_provider_stop(void);
    void musickit_provider_skip_to_next(void);
    void musickit_provider_skip_to_previous(void);

How the overlay uses it:

- `MusicAuthorization.currentStatus` and `request()` ask the provider.
- `MusicSubscription.current` can play the catalog when access is
  authorized and the provider says the catalog plays; it can become a
  subscriber when access is authorized and the catalog does not play.
  `hasCloudLibraryEnabled` is always false.
- `ApplicationMusicPlayer.shared` keeps the queue. `play()` hands the
  provider the queue's current entry (else its first) as a container, by
  the kind and identifier of the item's play parameters (`album`,
  `playlist`, `radioStation`), the first time after the queue is set or the
  player stopped; after that it resumes with `musickit_provider_play`.
  `pause()`, `stop()`, `skipToNextEntry()` and `skipToPreviousEntry()`
  forward the commands; `state.playbackStatus` and `playbackTime` read the
  provider. The provider cannot seek or change speed, so seeking,
  `restartCurrentEntry()`, setting `playbackTime` and setting
  `playbackRate` have no effect, and the repeat and shuffle modes are kept
  but not passed on.
- Items come from decoding Apple Music API resource objects (`id`, `type`
  and `attributes.playParams`); without decoded play parameters an item
  plays by its own identifier.

## Tests

`Package.swift` and `Tests/` are a SwiftPM package for running the tests
natively on macOS, with no provider and with a stand-in one:

    swift test --package-path Overlays/MusicKit

## What it still lacks

`Scripts/check-overlay.sh` against the SDK's `MusicKit.tbd` reports 17,410
exported symbols missing on macOS (x86_64) and 17,405 on iOS (arm64): the
framework is large. Missing are:

- catalog and library requests (`MusicCatalogResourceRequest`,
  `MusicCatalogSearchRequest`, `MusicLibraryRequest`, `MusicDataRequest`
  and their responses), so an item is made only by decoding;
- the items' attributes and relationships (titles, artwork, tracks and the
  like) and the other item types (`Song`, `Track`, `Artist`, `MusicVideo`
  and more), with `MusicItemCollection`;
- the queue's `entries` collection, `Entry`'s `item`, `title`, `subtitle`
  and `artwork`, the queue initializers that start at a track or playlist
  entry, `MusicPlayer.Transition`, `SystemMusicPlayer`,
  `MusicSubscription.subscriptionUpdates` and `MusicSubscription.Error`;
- the library, recommendations, token providers and the SwiftUI views.

`include/module.modulemap` declares an empty `MusicKit` Clang module,
because the SDK's framework is Swift-only and the build script compiles
every overlay over an underlying module of its name.
