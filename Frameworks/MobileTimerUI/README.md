# MobileTimerUI

The private framework with Clock's views: a clock with hands, the rows of the world clock, a stopwatch's time and a timer's ring. It has no
public header or documentation. Mac Catalyst and iOS have it, and macOS programs don't.

## Layout

- `include/MobileTimerUI`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Private/Sources/MobileTimerUIPrivate`: the texts, where hands point, and what a ring is doing. It builds on Linux.
- `Sources`: the views, over the system's UIKit. `Keeper.swift` has one timer for all clocks that go.

## Behavior

The test expects what Apple's framework does on macOS 27.0, and passes when it is linked to that too. The clock, the ring, the row and the
symbol were also drawn with both and compared by eye. These are different:

- A clock goes when it is started. Apple's only does with a run mode.
- The day that a row names is that of the date it is given. Apple's takes the time it is now.
- A clock whose time zone changes becomes light or dark at once.
- "Today", "HRS" and the other words are in English.
- `MTUIShouldUseLargePadLayout` says yes from 1024 points on. Only a no was observed, for 960 x 600.

## Not implemented

The other classes: the views of alarms, the row with a switch, and the pages to select from. Of the clock's class methods, those that give sizes,
colors and pictures of its parts.

## Checking

```sh
Scripts/test-implemented-framework.sh MobileTimerUI
swift test --filter MobileTimerUIPrivateTests
FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh MobileTimerUI .build/ios
```
