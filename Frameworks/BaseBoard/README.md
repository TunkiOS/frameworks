# BaseBoard

A private framework of helpers that Apple's own frameworks and programs share. It has no public header or documentation, so only the one function
is here that programs were seen to need.

## Layout

- `include/BaseBoard`: a header written for this project. The name is in the SDK's list of exports.
- `Sources`: `BSDispatchMain`.
- `Tests`: a program in Objective-C, which also runs against Apple's framework.

## Behavior

`BSDispatchMain` runs a block on the main thread: at once when it is called there, and through the main queue when it is called elsewhere.

## Not implemented

All classes and all other functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh BaseBoard
```
