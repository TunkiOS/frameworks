# UIKitMacHelper

The private framework that connects UIKit with AppKit for iPad programs on a Mac. It has no public header or documentation; only the two
functions are here that read what the user's defaults say about such a program.

## Layout

- `include/UIKitMacHelper`: a header written for this project. The names are in the SDK's list of exports.
- `Sources`: `UINSDefaultsScaleFactor` and `UINSDefaultsUserInterfaceIdiomMac`.
- `Tests`: a program in Objective-C, which also runs against Apple's framework.

## Not implemented

`UINSSharedApplicationDelegate` and the class behind it, which make AppKit's windows for UIKit's, and all other functions and classes of the
framework. What the shared delegate does couldn't be told from outside, so it has no stand-in here.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh UIKitMacHelper
```
