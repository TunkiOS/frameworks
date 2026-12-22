# iPod

The private framework that programs such as iTunes find iPods in disk mode with: the ones that are mounted, with their names, numbers and
mount points. It has no public header or documentation, so only the functions that programs are known to call are here.

## Layout

- `include/iPod`: a C header, written for this project. The names are the ones in the SDK's list of exports.
- `Private/Sources/iPodPrivate`: what tells an iPod from other disks, the number that tells it from others, and its switches. It
  builds on Linux.
- `Sources`: the functions, over DiskArbitration and IOKit. The references are Objective-C objects, so `CFRetain`, `CFRelease` and
  `CFEqual` work on them.

## Behavior

- An iPod is a mounted disk whose vendor is Apple and whose model is iPod.
- Its number is its serial number, which is the FireWire GUID in hexadecimal digits.
- With no iPod, `iPodCopyConnected` returns -25170. Missing arguments give -25171.
- Preferences are three switches, numbered 1 to 3. They are kept for as long as the program runs.

## Not implemented

- Events: the numbers of the kinds of event aren't known, so the callback is never called.
- Locks keep nobody out.
- These exports, whose arguments aren't known: `iPodCopyConnectedWithOptions`, `iPodCreate`, `iPodGetLockCount`, `iPodIsDiskAniPod`,
  `iPodRegisterServer`, `iPodRegisterWithServerWithOptions`, `iPodServerBroadcastMessage`, `iPodServerRegister`.

## Uncertain

The types of the callback and of the switches' values, and what each switch means, come from how programs are known to use them.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh iPod
swift test --filter iPodPrivateTests
```
