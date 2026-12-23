# ToneKit

The private framework with the picker for ringtones and alert sounds. It is built on ToneLibrary. It has no public header or documentation,
so only the class that programs such as Clock are known to use is here.

## Layout

- `include/ToneKit`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Private/Sources/ToneKitPrivate`: which tones are offered for a type of alert, the rows, and what is picked. It builds on Linux.
- `Sources`: `TKTonePickerViewController` with its pop-up button.

## Behavior

- Calls, alarms, timers and classrooms get ringtones, and the other types get the shorter alerts. The older ones are in a submenu.
- The default tone comes first in its list, or has a group of its own at the top.
- `selectedToneIdentifier` is nil for the default without a group. When a program picks a tone that isn't offered, the delegate hears what
  was picked in its place.
- Picking a tone plays it once.

## Not implemented

- The style with a list: both styles have the pop-up button.
- Titles in other languages than English, tones from the iTunes Store, and all other classes and functions.
- `topic` is only kept.

## Differences

- Changing the default while an older tone is picked makes Apple's pick the tone in the next row. This one keeps the tone.
- With an alert type of 0, Apple's gives 0 as its style.

## Uncertain

What a person's pick of the default tells the delegate in Apple's, which wasn't tried because it is heard. Here it is the tone's own
identifier.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh ToneKit
swift test --filter ToneKitPrivateTests
```
