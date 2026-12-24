# SwiftUICore

The `SwiftUICore` module of SwiftUI.framework: views, layout, the
environment, animation, gestures, shapes, text and the graph that drives
them, from a vendored copy of OpenSwiftUI (MIT, see `LICENSE`). It is
compiled with SwiftUI's ABI name, as the SDK's is, and linked into
SwiftUI.framework.

- `Sources/SwiftUICore`: the Swift module.
- `Sources/SwiftUI_SPI`: its C and Objective-C helpers and the shims of
  system interfaces it calls.
- `Sources/SwiftUIMacros`: its macros (`@Entry` and the like), built for the
  host.

`Frameworks/SwiftUI/Package.swift` builds it with the rest of the stack, and
`Scripts/build-swiftui.sh` links it; `Frameworks/SwiftUI/README.md` says
where the sources come from and what was changed.

The system's SwiftUICore is an image of its own under UIKit, which declares
`UITraitBridgedEnvironmentKey` over its `EnvironmentKey`. This one is not
under UIKit: the Swift module imports nothing of UIKit's, but its objects
link ten symbols from UIKit on iOS (two on Mac Catalyst, where AppKit has
the other eight). They are the text classes and constants the SDK keeps in
UIFoundation and UIKitCore: `NSParagraphStyle`, `NSMutableParagraphStyle`,
`NSTextAttachment`, `NSStringDrawingContext`, `NSAdaptiveImageGlyph`,
`NSTextGraphicsContextProvider`, `NSTextEncapsulation` and two attribute
names. Six of `SwiftUI_SPI`'s Objective-C sources include `UIKit/UIKit.h`,
and look its classes up by name when they run. `Frameworks/UIKit/README.md`
("`UITraitBridgedEnvironmentKey`") has the measurements.

The headers in `include/` are the SDK's public C and Objective-C interface,
and `Sources/Placeholders.m` its placeholders, as for every scaffolded
framework; the Swift build doesn't use them.
