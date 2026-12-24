# AVFoundationCF

A private framework with AVFoundation's playback as functions in C over Core Foundation objects. It has no public header or documentation; the
functions are here that programs were seen to need for playing an item or a queue of items.

## Layout

- `include/AVFoundationCF`: a header written for this project. The names are in the SDK's list of exports.
- `Sources/Objects.m`: the three kinds of object and the functions. Each object holds one of AVFoundation's, which does the work.
- `Tests`: a program in Objective-C, which also runs against Apple's framework.

## Behavior

- An asset, an item and a player are Core Foundation objects with their own types; a queue player has the type of a player.
- A queue gives back the same item objects that were put into it, and refuses an item that it has already (status -12780).
- Volume, muting, rate, status and times are AVFoundation's. A time that isn't a number yet is given as zero.

## Differences

- The options of assets and players aren't looked at.
- The queues that objects are made with are kept, and nothing is sent to them: there are no notifications here.
- Apple's functions stop the program for a NULL player or item. These give zero.

## Not implemented

Notifications, loading of values with callbacks, tracks, layers and video output, seeking, metadata, protected content, and all other functions of
the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AVFoundationCF
```
