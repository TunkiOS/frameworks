# ActivityKit

The public C and Objective-C interface of ActivityKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called. The Swift API is here too, and
behaves as described below.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).

## Swift API

The Swift API of `ActivityKit`, Live Activities: `ActivityAttributes`, `Activity` with its `request`,
`update` and `end` methods and update streams, `ActivityContent`, `ActivityState`, `ActivityStyle`,
`AlertConfiguration`, `ActivityUIDismissalPolicy`, `PushType`, `ActivityAuthorizationInfo` and
`ActivityAuthorizationError`. The declarations are the module's public API, which programs built
against the SDK link to; the code behind them is this project's own.

It has no system service behind it, so it provides no activities: `ActivityAuthorizationInfo`
reports activities as disabled, every `request` throws `ActivityAuthorizationError.unsupported`,
`Activity.activities` is empty, `update` and `end` do nothing, and the update sequences finish
without yielding.

The Swift sources are in `Sources/Overlay` and are compiled into the framework's binary with the
Objective-C ones. It builds for `x86_64-apple-macos15.0`, `arm64-apple-macos15.0`,
`arm64-apple-ios18.0` and `x86_64-apple-ios18.0-simulator`; the framework's own declarations are
iOS-only (`@available(iOS ...)`).

`Scripts/check-overlay.sh`, with `<output directory>/ActivityKit.framework/ActivityKit` as its
first argument, compares the binary's symbols with the SDK's `ActivityKit.tbd`. That stub lists the
framework's own symbols too (its internal Swift types such as the `AC*` activity descriptors,
`Watchdog` and their logging helpers). Against it about 2,000 symbols are missing; they are
internals of the framework, not of the public API above.

## What is not

- Exports that no public header declares.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ActivityKit .build/scaffolds/ActivityKit
Scripts/check-scaffold.py ActivityKit
```
