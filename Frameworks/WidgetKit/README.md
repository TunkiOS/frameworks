# WidgetKit

The public C and Objective-C interface of WidgetKit for 64-bit macOS, and the app-facing part of its Swift API.
The C and Objective-C interface has no behavior yet: every function and method in it stops the program when it is called.

## What is here

- 2 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).
- 4 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## Swift API

The `WidgetKit` module's app-facing API: `WidgetCenter` (`shared`, reload and invalidate requests, the list of configured
widgets, `UserInfoKey`), `WidgetFamily`, `WidgetInfo`, and the `widgetAccentable` view modifier. Its declarations are the
module's public API and binary interface, which programs built against the SDK link to; the code behind them is this
project's own. There is no widget host behind it: no widget is ever configured, so the configuration lists are empty and
reload and invalidate requests do nothing.

The Swift sources are in `Sources/Overlay` and are compiled into the framework's binary with the Objective-C ones. They
depend on the `SwiftUI` module.

`Scripts/check-overlay.sh`, with the framework's binary (`<output directory>/WidgetKit.framework/WidgetKit`) as its first
argument, compares its symbols with the SDK's `WidgetKit.framework/WidgetKit.tbd`, which lists about 4,800 Swift symbols
that are not exported. The widget definition API (`Widget`, `WidgetBundle`, timeline providers and entries, configurations,
families' sizing, relevance, controls and the like) is not provided here.

## What is not

- Exports that no public header declares, and the Swift API that `Swift API` above lists as missing.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh WidgetKit .build/scaffolds/WidgetKit
Scripts/check-scaffold.py WidgetKit
```
