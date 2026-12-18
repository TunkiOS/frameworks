# Accessibility

The Swift overlay of the `Accessibility` module: the accessibility
attribute scope for attributed strings (`AttributeScopes.AccessibilityAttributes`
with heading level, custom text, textual context and the speech
attributes, including Markdown decoding and Objective-C conversion), the
`AccessibilityNotification` types (`Announcement`, `LayoutChanged`,
`ScreenChanged`, `PageScrolled`), and two settings other frameworks read
(`AccessibilitySettings.animatedImagesEnabled` and
`AXAssistiveAccessEnabled()`), which report a device with no assistive
features on. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own. Posting a notification does nothing here, as
nothing is listening.

It is compiled as the module `Accessibility` over the SDK's framework
headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Accessibility <output directory>

which writes `libswiftAccessibility.dylib`, installed as
`/usr/lib/swift/libswiftAccessibility.dylib`. It builds for macOS (x86_64
and arm64), iOS (arm64) and the iOS simulator (x86_64).

The SDK has no `libswiftAccessibility.tbd`; `Scripts/check-overlay.sh`
against the framework's `Accessibility.tbd` lists 112 symbols missing.
They are the framework's own Swift API, which the framework exports itself
and this overlay does not replace:

- the `_info` and `_kind` requirements of `_AccessibilityNotifications`
  and their witnesses on the four notification types, with
  `AccessibilityNotification.Kind` and its cases;
- the chart descriptor API (`AXChartDescriptor`, `AXNumericDataAxisDescriptor`,
  `AXDataPoint` and its `Value`), the braille API (`AXBrailleMap`,
  `AXBrailleTable`, `AXBrailleTranslationResult`);
- the rest of `AccessibilitySettings` (preferences, their change
  notifications and messages, `openSettings(for:)`), and the C functions
  `AXAnimatedImagesEnabled()` and `AXPrefersHorizontalTextLayout()`.
