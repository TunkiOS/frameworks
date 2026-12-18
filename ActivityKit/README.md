# ActivityKit

The Swift API of `ActivityKit`, Live Activities: `ActivityAttributes`,
`Activity` with its `request`, `update` and `end` methods and update
streams, `ActivityContent`, `ActivityState`, `ActivityStyle`,
`AlertConfiguration`, `ActivityUIDismissalPolicy`, `PushType`,
`ActivityAuthorizationInfo` and `ActivityAuthorizationError`. The
declarations are the module's public API, which programs built against the
SDK link to; the code behind them is this project's own.

This overlay has no system service behind it, so it provides no activities:
`ActivityAuthorizationInfo` reports activities as disabled, every `request`
throws `ActivityAuthorizationError.unsupported`, `Activity.activities` is
empty, `update` and `end` do nothing, and the update sequences finish
without yielding.

It is compiled as the module `ActivityKit` over the SDK's framework:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh ActivityKit <output directory>

which writes `libswiftActivityKit.dylib`, installed as
`/usr/lib/swift/libswiftActivityKit.dylib`. It builds for
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`; the framework's own declarations are
iOS-only (`@available(iOS ...)`).

The SDK has no `libswiftActivityKit.tbd`, so `Scripts/check-overlay.sh` can
only be run against the framework's `ActivityKit.tbd`, which lists the
framework's own symbols (its internal Swift types such as the `AC*`
activity descriptors, `Watchdog` and their logging helpers) and not an
overlay's. Against it about 2,000 symbols are missing; they are internals
of the framework, not of the public API above.
