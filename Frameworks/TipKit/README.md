# TipKit

The `TipKit` framework, in part: the API apps declare their tips
with (the `Tip` protocol and `AnyTip`, `Tips.configure` and its options,
events and their donations, parameters, rules and `Tips.RuleBuilder`,
actions, tip options, `TipGroup`, `TipKitError`, `TipView`, the tip styling
modifiers, and on iOS `TipUIView`). Its declarations are the module's public
API and binary interface, which programs built against the SDK link to.

This build keeps no datastore: nothing is stored, rules are accepted but
never evaluated, every tip stays pending and its views draw nothing.

It is compiled as the module `TipKit`:

    FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh TipKit <output directory>

which writes `TipKit.framework`, with the Swift module inside. Its binary
has the install name of the SDK's stub:
`/System/Library/Frameworks/TipKit.framework/TipKit` on iOS and its
simulator, `/System/Library/Frameworks/TipKit.framework/Versions/A/TipKit`
on macOS and Mac Catalyst. It builds for macOS (x86_64 and arm64), iOS and
the iOS simulator; the UIKit view `TipUIView` exists only where UIKit does,
so the macOS build has no AppKit counterpart yet.

`Scripts/check-overlay.sh` compares the symbols of the framework's binary,
`<output directory>/TipKit.framework/TipKit`, with the SDK's `TipKit.tbd`.
About 840 symbols are still missing, mainly:

- the view styles and `TipView` initializers and modifiers (`popoverTip`,
  `tipViewStyle`, `tipAnchor`, `tipBackgroundInteraction`, style
  configuration types);
- the UIKit classes `TipUIPopoverViewController`, `TipUICollectionViewCell`,
  `TipUICollectionReusableView`, and most of `TipUIView`'s members;
- the macOS views;
- `TipGroup`'s remaining members, the event filtering API
  (`donatedWithin`, `largestSubset`, `smallestSubset`) and the predicate
  expressions the SDK declares for rules;
- many of the entry points of types that are declared here.
