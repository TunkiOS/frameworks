# WidgetKit

The Swift overlay of the `WidgetKit` module's app-facing API: `WidgetCenter`
(`shared`, reload and invalidate requests, the list of configured widgets,
`UserInfoKey`), `WidgetFamily`, `WidgetInfo`, and the `widgetAccentable`
view modifier. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own. There is no widget host behind it: no widget is
ever configured, so the configuration lists are empty and reload and
invalidate requests do nothing.

It is compiled as the module `WidgetKit` over the SDK's headers and depends
on the `SwiftUI` module:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh WidgetKit <output directory>

which writes `libswiftWidgetKit.dylib`, installed as
`/usr/lib/swift/libswiftWidgetKit.dylib`.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`WidgetKit.framework/WidgetKit.tbd` (the SDK has no `libswiftWidgetKit.tbd`),
which lists about 4,800 Swift symbols this overlay does not export. The widget definition API
(`Widget`, `WidgetBundle`, timeline providers and entries, configurations,
families' sizing, relevance, controls and the like) is not provided here.
