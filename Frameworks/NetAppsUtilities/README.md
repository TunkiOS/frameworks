# NetAppsUtilities

A private framework of helpers that MobileTimer and others are built on. It has no public header or documentation, so only the part that
those need is here: futures, promises, and the schedulers that run their blocks.

## Layout

- `include/NetAppsUtilities`: headers written for this project. The names and types are the ones the Objective-C runtime lists on
  macOS 27.0.
- `Private/Sources/NetAppsUtilitiesPrivate`: how a future ends, waiting for several, cancelation, and where work runs. It builds on Linux.
- `Sources`: the classes.

## Behavior

- A future ends once: with a result, an error, both, or neither. Its blocks run where that happens, or at once if it was before.
- Canceling a future doesn't cancel those it was made of.
- `combineAllFutures:` fails with the first error, without waiting for the others. A future with neither a result nor an error counts as
  failed, with code 330669 in `NAErrorDomain`.
- A block of `flatMap:` or `recover:` that returns nil leaves its future without an end.

## Not implemented

- The other classes and functions, such as the timers, the observers, the caches, and the builders of `isEqual:` and `hash`.
- Checks that a future is used on one thread at a time.

## Differences

A lazy future is a plain `NAFuture` here, and a private subclass in Apple's.

## Uncertain

What becomes of a future with neither a result nor an error when errors are ignored. Here its error is among the results.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh NetAppsUtilities
swift test --filter NetAppsUtilitiesPrivateTests
```
