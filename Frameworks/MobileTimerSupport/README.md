# MobileTimerSupport

The private framework that makes MobileTimer's stopwatches run for a view. It has no public header or documentation.

## Layout

- `include/MobileTimerSupport`: headers written for this project. The names and types are the ones the Objective-C runtime lists on
  macOS 27.0.
- `Private/Sources/MobileTimerSupportPrivate`: the stopwatch with its laps. It builds on Linux.
- `Sources`: `MTStopwatchViewModel` and `DefaultDateProvider`.
- `Tests`: a program. With `ONLY_VALUES=1` it leaves out the models, because on Apple's framework their manager has the person's stopwatch.

## Differences

- While a stopwatch runs, Apple's shows the real time whatever the date provider says. This one always asks the date provider.
- The adjusted times are the times. Apple's differ from them by up to some hundredths of a second.
- Times are shown 60 times a second by a timer of the main run loop.
- `broadcastUpdates` makes no difference. What it does in Apple's isn't known.

## Not implemented

All other classes of the framework, and `sourceIdentifier`.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MobileTimerSupport
swift test --filter MobileTimerSupportPrivateTests
```
