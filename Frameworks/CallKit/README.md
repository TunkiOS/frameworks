# CallKit

The calls of an app: their provider, what watches them, and what asks for changes to them. On macOS there is only
`CXProviderConfiguration`; the rest is for iOS, Mac Catalyst and watchOS.

## What is here

- `CallKitPrivate`: the calls a program has with their groups and the rules for changing them, and the order that a call
  directory's numbers come in. It builds and is tested on Linux.
- The actions, transactions, handles and call updates, with copies and archives.
- `CXCallController` gives a transaction to the program's own `CXProvider`, whose delegate fulfills its actions or lets them
  fail. An action that nothing finishes in a minute times out.
- `CXCallObserver` tells of the changes, for the calls of its own program.

## What is not

- The system's part in calls: nothing rings, shows a call or knows the calls of other programs. An incoming call is refused with
  `CXErrorCodeIncomingCallErrorUnentitled`, so that the app can show it itself.
- Call directory extensions. None is found, and an extension's entries are checked for their order but not kept.
- Settings of a call that only the system would show, such as the dates of actions and the values of a `CXCallUpdate`.
- `provider:didActivateAudioSession:` when the program doesn't have AVFAudio's `AVAudioSession`.
- Function-like macros: `CX_CLASS_AVAILABLE`.

## Checking

```sh
swift test --filter CallKitPrivateTests
Scripts/test-implemented-framework.sh CallKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CallKit .build/scaffolds/CallKit
Scripts/check-scaffold.py CallKit
```
