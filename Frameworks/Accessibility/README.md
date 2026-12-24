# Accessibility

[Accessibility](https://developer.apple.com/documentation/accessibility): what programs tell assistive technologies beyond the labels
of their views. There is no assistive technology here, so these objects keep what they are given and answer it back. The Swift
interface is in `Sources/Overlay`, in the same binary.

## Behavior

The tests expect what Apple's Accessibility does, and pass with it too. These are different on purpose:

- Copies of charts keep their direction and frame, and copies of axes their scale. Apple's lose them.
- `AXMathExpressionTable` and `AXMathExpressionRow` have the expressions they are made with. Apple's have none.
- Equal contents have equal hashes.
- The settings have the values of a new system, and no settings open.
- `AXLiveAudioGraph` makes no sound.

## Swift API

The Swift sources are in `Sources/Overlay` and are compiled into the framework's binary with the Objective-C ones. They have:

- The accessibility attribute scope for attributed strings: `AttributeScopes.AccessibilityAttributes` with heading level, custom
  text, textual context and the speech attributes, including Markdown decoding and Objective-C conversion.
- The `AccessibilityNotification` types: `Announcement`, `LayoutChanged`, `ScreenChanged` and `PageScrolled`. Posting a
  notification does nothing here, as nothing is listening.
- `AccessibilitySettings.animatedImagesEnabled`, a setting other frameworks read. With `AXAssistiveAccessEnabled()`, which the
  framework's C function defines, it reports a device with no assistive features on.

Their declarations are the module's public API and binary interface, which programs built against the SDK link to; the code
behind them is this project's own. They build for macOS (x86_64 and arm64), iOS (arm64) and the iOS simulator (x86_64).

The SDK has no stub for the Swift API apart from the framework's `Accessibility.tbd`, which `Scripts/check-overlay.sh` compares
the binary with:

```sh
Scripts/check-overlay.sh <output directory>/Accessibility.framework/Accessibility "$(xcrun --sdk macosx --show-sdk-path)/System/Library/Frameworks/Accessibility.framework/Accessibility.tbd"
```

The binary lacks 112 of its Swift symbols. They are:

- the `_info` and `_kind` requirements of `_AccessibilityNotifications` and their witnesses on the four notification types, with
  `AccessibilityNotification.Kind` and its cases;
- the chart descriptor API (`AXChartDescriptor`, `AXNumericDataAxisDescriptor`, `AXDataPoint` and its `Value`), the braille API
  (`AXBrailleMap`, `AXBrailleTable`, `AXBrailleTranslationResult`);
- the rest of `AccessibilitySettings` (preferences, their change notifications and messages, `openSettings(for:)`), and the Swift
  functions `AXAnimatedImagesEnabled()` and `AXPrefersHorizontalTextLayout()`, whose C functions the framework has.

## Not implemented

These stop the program (`Sources/Placeholders.m`):

- Braille: maps, tables and translation.
- `AXNameFromColor`.

And there is nothing for hearing devices, which are on iOS only, nor for exports that no public header declares.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh Accessibility
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Accessibility .build/scaffolds/Accessibility
Scripts/check-scaffold.py Accessibility
```
