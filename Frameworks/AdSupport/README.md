# AdSupport

[AdSupport](https://developer.apple.com/documentation/adsupport): the identifier that advertising may use.

## Behavior

Nobody allows tracking here, so the identifier is all zeros and tracking isn't enabled, as Apple's says of a person who doesn't
allow it.

## Not implemented

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AdSupport
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AdSupport .build/scaffolds/AdSupport
Scripts/check-scaffold.py AdSupport
```
