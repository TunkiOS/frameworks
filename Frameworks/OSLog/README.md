# OSLog

A clean-room implementation of the OSLog framework, which reads messages back from the log: Objective-C headers
(`include/OSLog`) and classes written in Swift with `@objc @implementation` (`Sources`). `OSLogStore`'s factory
methods are in Objective-C (`OSLogStoreFactories.m`), since Swift takes them for initializers.

## OSLogPrivate

`Private` holds the logic, which builds on Linux too: a message and its levels, splitting a format into its
components, and reading messages in either order from a position.

## Where messages come from

The store of the current process reads what the library that implements `os_log` keeps. That library exports two C
functions, `os_log_recorded_range` and `os_log_recorded_message`, which `Sources/Recorder.swift` describes. Without
them, making the store fails with `NSFeatureUnsupportedError`.

## What is not here

- The system's store and log archives, which fail with `NSFeatureUnsupportedError`.
- Activities, signposts and boundaries: their classes are here and can be archived, and no store gives them.
- A message's activity and the library that sent it, which reads as the process.

A store here starts at the position asked for and reads backwards when asked, as Apple documents. On macOS 27 the
system's store of the current process does neither.

## Checking

```sh
swift test --filter OSLogPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh OSLog
Scripts/check-scaffold.py OSLog
```

The Swift API is a library of its own (`Overlays/OSLog`).
