# Intents

The Swift overlay of the `Intents` module: the intents', responses',
reservations' and resolution results' initializers and properties with
optional Swift numbers in place of the `NSNumber`s the headers refine for
Swift, `INShortcut` and `INMediaDestination` as Swift enums bridged to
their Objective-C classes, `INParameter` and image parameters named by key
path, and `NSString.deferredLocalizedIntentsString`. Its declarations are
the module's public API and binary interface, which programs built against
the SDK link to; the code behind them is this project's own. It replaces
the Swift 5.0 overlay Xcode ships as a file.

It is compiled as the module `Intents` over the SDK's Objective-C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Intents <output directory>

which writes `libswiftIntents.dylib`, installed as
`/usr/lib/swift/libswiftIntents.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

`swiftc-flags` gives it the `_swift_FORCE_LOAD_$_swiftIntents` symbol
programs built against the overlay reference, and aliases the protocol
requirements base descriptor of `_INIntentSetImageKeyPath` to its protocol
descriptor: the protocol has no requirements, so nothing is reached
through the base, but Apple's compiler exported it and today's doesn't.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftIntents.tbd`. What it still lacks (37) are the initializing entry
points (`fc`) of the convenience initializers on Objective-C classes
(`INFocusStatus(isFocused:)`, `INParameter(keyPath:)` and those of the
intents and reservations), which Swift doesn't emit for them; the
allocating ones programs call are there.

Behavior beyond a thin wrapper:

- most of this API (the car, ride, media, workout, call, task, photo and
  reservation intents, `INParameter`, `INMediaDestination`, image
  parameters) is unavailable on macOS, as in the SDK: it is here for the
  symbols the SDK's stub lists for the library it shares with Mac Catalyst;
- `INSetProfileInCarIntent`'s older initializers, which named a profile's
  label, all go to the designated initializer, the label as the name;
  `INCallRecord`'s caller becomes its one participant;
- `INShortcut(intent:)` is nil when Intents finds the intent invalid for a
  shortcut, as the Objective-C initializer is.
