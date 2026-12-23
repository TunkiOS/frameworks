# Symbols

The public Objective-C interface of Symbols for 64-bit macOS: the values
that describe how a symbol image animates. It has effect options and repeat
behaviors, the effects (pulse, bounce, variable color, scale, appear,
disappear, wiggle, rotate, breathe, draw on and draw off), and the content
transitions (replace, magic replace and automatic). They only hold state.
Running an animation is up to the frameworks that draw symbols.

## What is here

- 2 headers, with the declarations the SDK fixes.
- All 18 classes, in `Sources/NSSymbolEffect.m`. Each one copies, and each
  one archives with secure coding in the system's format.
- Tests in `Tests/main.swift`. They read the archives, because the classes
  have no other readable state. The same program passes against the
  system's Symbols on macOS 27.0.

## Behaviour

- Effects, transitions and options are equal only to themselves. A copy,
  or a variant (`effectWithByLayer` and the like), is a new object.
- An archive of an effect or a transition keeps only its kind, as
  `_effectType`. Its direction and layering are not kept, as on the system.
- An archive of options keeps `_repeatBehavior`, `_repeatCount`,
  `_repeatDelay`, `_prefersContinuous` and `_speed`. A repeat behavior keeps
  the same keys without the speed. `_repeatBehavior` is 0 for the effect's
  own repeating, 1 for periodic and 2 for a set count.

## What is not

- Exports that no public header declares, and the Swift interface (the
  `SymbolEffect` protocols and value types of the Swift overlay).

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Symbols
Scripts/check-scaffold.py Symbols
```
