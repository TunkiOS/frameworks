# GroupActivities

The Swift overlay of the `GroupActivities` framework: the declarations of
shared activities (SharePlay) that apps bind to, with behavior for a system
that has no call to share an activity in. That covers `GroupActivity` and its
default members, `GroupSession` with its state, `GroupSession.Sessions`,
`GroupStateObserver`, `GroupSessionMessenger` with its message sequences and
delivery modes, `Participant` and `Participants`, `GroupActivityMetadata`
with its activity types and lifetime policies, `BroadcastOptions` and
`SceneAssociationBehavior`. The code behind the declarations is this
project's own.

It is compiled as the module `GroupActivities` over the SDK's framework
headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh GroupActivities <output directory>

which writes `libswiftGroupActivities.dylib`, installed as
`/usr/lib/swift/libswiftGroupActivities.dylib`. The module builds for
x86_64 and arm64 macOS, arm64 iOS and the x86_64 iOS simulator.

How it behaves:

- `GroupStateObserver.isEligibleForGroupSession` is false.
- `GroupActivity.activate()` returns false and `prepareForActivation()`
  returns `.activationDisabled`.
- The sequence of sessions for an activity type, and of messages from a
  messenger, ends at once without an element.
- Sending a message succeeds without delivering it anywhere.
- `GroupActivityMetadata` encodes and decodes its title, subtitle and
  fallback URL.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`GroupActivities.tbd`. About 6,000 symbols are still missing. Most belong to
the framework's internals rather than to its public API: the coordinators
and topic and link managers behind a real session, the playback and spatial
templates, the journal and presence types, and the dispatch thunks,
witnesses and metadata that go with them. The rest are members of the public
types that this overlay does not give a real implementation to (the full
`GroupSession` and `GroupActivityMetadata` surfaces, the system coordinator
and its spatial and playback APIs) and extensions on other frameworks'
types (`CKShare`, AVFoundation's playback coordinator).
