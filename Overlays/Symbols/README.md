# Symbols

The Swift overlay of the `Symbols` framework: the API of SF Symbols'
effects, which programs pass to SwiftUI's `symbolEffect` modifiers and
content transitions. It provides the `SymbolEffect` protocol, each effect
(`pulse`, `bounce`, `variableColor`, `scale`, `appear`, `disappear`,
`replace` with `MagicReplace`, `automatic`, `wiggle`, `rotate`, `breathe`,
`drawOn`, `drawOff`) and the variants each one offers, `SymbolEffectOptions`
with `RepeatBehavior`, and the marker protocols that say where an effect may
be used (`TransitionSymbolEffect`, `ContentTransitionSymbolEffect`,
`IndefiniteSymbolEffect`, `DiscreteSymbolEffect`).

Nothing is animated here: an effect is a value that records its kind and the
variants chosen, which views compare to tell one effect from another. The
declarations are the module's public API, which programs built against the
SDK link to; the code behind them is this project's own.

It is compiled as the module `Symbols` over the SDK's headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh Symbols <output directory>

which writes `libswiftSymbols.dylib`, installed as
`/usr/lib/swift/libswiftSymbols.dylib`. It builds for all four CI targets
(macOS x86_64 and arm64, iOS arm64, and the x86_64 iOS simulator).

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`Symbols.tbd`. That stub also lists the Objective-C part of the framework,
so most of what it still lacks is outside this module's Swift side:

- the Objective-C classes `NSSymbolEffect`, `NSSymbolContentTransition` and
  their subclasses, and the `objcRepresentation` and
  `swiftTransitionEffect` members that bridge to them;
- the style enums and stored properties the real effect types carry (for
  example `WiggleSymbolEffect.style` and `isLayered`), whose layout compiled
  programs may depend on;
- protocol conformance and metadata symbols for those types.
