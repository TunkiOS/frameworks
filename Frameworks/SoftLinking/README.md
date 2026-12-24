# SoftLinking

A private framework that Apple's frameworks use to open a library only when they need it. It has no public header or documentation; its two
functions are here.

## Layout

- `include/SoftLinking`: a header written for this project. The names are in the SDK's list of exports.
- `Sources`: `_sl_dlopen` and `_sl_dlopen_audited`.
- `Tests`: a program, which also runs against Apple's framework.

## Behavior

Both open the first library of a list that loads, lazily, so that its handle finds only its own symbols. `_sl_dlopen` also gives the loader's
messages when none loads.

## Differences

The messages are the ones of the loader here, so their wording after the path may differ from Apple's.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SoftLinking
```
