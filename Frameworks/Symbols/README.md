# Symbols

The public Objective-C interface of Symbols for 64-bit macOS: the values
that describe how a symbol image animates. It has effect options and repeat
behaviors, the effects (pulse, bounce, variable color, scale, appear,
disappear, wiggle, rotate, breathe, draw on and draw off), and the content
transitions (replace, magic replace and automatic). They only hold state.
Running an animation is up to the frameworks that draw symbols. The Swift
API of the same effects is here too.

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

## Swift API

The API of SF Symbols' effects, which programs pass to SwiftUI's
`symbolEffect` modifiers and content transitions. It provides the
`SymbolEffect` protocol, each effect (`pulse`, `bounce`, `variableColor`,
`scale`, `appear`, `disappear`, `replace` with `MagicReplace`, `automatic`,
`wiggle`, `rotate`, `breathe`, `drawOn`, `drawOff`) and the variants each
one offers, `SymbolEffectOptions` with `RepeatBehavior`, and the marker
protocols that say where an effect may be used (`TransitionSymbolEffect`,
`ContentTransitionSymbolEffect`, `IndefiniteSymbolEffect`,
`DiscreteSymbolEffect`).

Nothing is animated here: an effect is a value that records its kind and the
variants chosen, which views compare to tell one effect from another. The
declarations are the module's public API, which programs built against the
SDK link to; the code behind them is this project's own.

The Swift sources are in `Sources/Overlay` and are compiled into the
framework's binary with the Objective-C ones. It builds for all four CI
targets (macOS x86_64 and arm64, iOS arm64, and the x86_64 iOS simulator).

`Scripts/check-overlay.sh`, with
`<output directory>/Symbols.framework/Symbols` as its first argument,
compares the binary's symbols with the SDK's `Symbols.tbd`. What the Swift
side still lacks:

- the `objcRepresentation` and `swiftTransitionEffect` members that bridge
  to the Objective-C classes `NSSymbolEffect`, `NSSymbolContentTransition`
  and their subclasses;
- the style enums and stored properties the real effect types carry (for
  example `WiggleSymbolEffect.style` and `isLayered`), whose layout compiled
  programs may depend on;
- protocol conformance and metadata symbols for those types.

## What is not

- Exports that no public header declares.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Symbols
Scripts/check-scaffold.py Symbols
```
