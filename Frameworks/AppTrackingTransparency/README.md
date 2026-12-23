# AppTrackingTransparency

[AppTrackingTransparency](https://developer.apple.com/documentation/apptrackingtransparency): whether a program may track the person who uses it.

## Behavior

Nobody is asked. The status is denied from the start, and a request is answered with the same on another queue.

## Not implemented

- A way for the person to allow tracking.
- iOS 27.2's request that prefers the expanded interface.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AppTrackingTransparency
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AppTrackingTransparency .build/scaffolds/AppTrackingTransparency
Scripts/check-scaffold.py AppTrackingTransparency
```
