# GameKit

Game Center for a machine without Game Center: nobody is signed in and nobody can be. A game keeps running, because
everything it asks for ends with the error that says so.

## Layout

- `include/GameKit`: the declarations the SDK fixes, with UIKit's types on iOS and Mac Catalyst.
- `Private/Sources/GameKitPrivate`: party codes, the course of a game activity, the limits of matches and leaderboards, and
  the identifiers of guests. It builds on Linux.
- `Sources`: the classes, in Objective-C, and `Bridge.swift`, which connects them to the private module.
- It re-exports GameController, GameplayKit, ModelIO, ReplayKit, SceneKit and SpriteKit, as the system's does.

## Behavior

- The local player is one object that isn't signed in. An `authenticateHandler` is called once, later and on the main queue,
  with `GKErrorCancelled` and no view controller.
- Every other request fails with `GKErrorNotAuthenticated`, or the same code of `GKGameSessionErrorDomain` for game sessions,
  later and on the main queue.
- Scores, achievements, match requests, leaderboards and game activities keep their values. Scores and achievements can be
  archived.
- The view controllers have nothing to show. Once one is on screen, it tells its delegate that the player is done, or that
  the search for a match failed.

## Not implemented

- Game Center itself: accounts, friends, matches, voice chat, saved games, leaderboards and achievements.
- The access point never shows, and doesn't call the handlers that go with its overlay.
- `GKSession` has no way to find another device.
- An activity's `partyURL` is nil.
- `GKVoiceChatService` and `GKPeerPickerController`, which macOS doesn't have, are missing on iOS.
- Exports that no public header declares, and the Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh GameKit
swift test --filter GameKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GameKit .build/scaffolds/GameKit
Scripts/check-scaffold.py GameKit
```
