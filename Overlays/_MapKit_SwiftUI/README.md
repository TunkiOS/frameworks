# _MapKit_SwiftUI

The Swift overlay of `_MapKit_SwiftUI`, the module that adds SwiftUI's
`Map` API to MapKit when both are imported. It provides `Map` with its
camera position binding, interaction modes and map styles, the map content
builder (`MapContent`, `Annotation`, `UserAnnotation`, `ForEach` support
and the builder's tuples), the camera types (`MapCamera`,
`MapCameraPosition`, `MapCameraBounds`, update contexts and frequencies),
and the map controls (`MapCompass`, `MapPitchToggle`,
`MapUserLocationButton`, `MapScaleView`). Its declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own.

It is compiled as the module `_MapKit_SwiftUI` against this repository's
SwiftUI, and in SwiftUI's Swift package, after SwiftUI is built for the
same target:

    OVERLAY_TARGET=arm64-apple-macos15.0 CONFIGURATION=release Scripts/build-swiftui.sh <output directory>
    OVERLAY_TARGET=arm64-apple-macos15.0 CONFIGURATION=release Scripts/build-swiftui-overlay.sh _MapKit_SwiftUI <output directory>

which writes `_MapKit_SwiftUI.framework` beside `SwiftUI.framework`,
installed where the SDK's is
(`/System/Library/Frameworks/_MapKit_SwiftUI.framework/Versions/A/_MapKit_SwiftUI`
on macOS, without `Versions/A` on iOS, and under `/System/iOSSupport` for
Mac Catalyst). The package is what lets it build `ForEach` over map
content (below). The SDK has no headers for this module, so `include/`
holds an empty module map that gives the build an underlying module to
compile over. It builds for macOS (x86_64 and arm64), iOS and Mac
Catalyst; the map view is an `MKMapView` hosted
through `UIViewRepresentable` or `NSViewRepresentable` as the platform
needs.

How it works:

- `Map` is an `MKMapView` with the map content's annotations drawn over it
  as SwiftUI views, positioned on the visible region's Mercator
  projection. A position binding moves the map; the map's moves are
  written back to it and reported to `onMapCameraChange`.
- Map content resolves to a list of items read from the values, not
  through the attribute graph; the graph-making requirements exist for
  the ABI.
- `ForEach` over map content (`init(_:content:)`, `init(_:id:content:)`
  and the `Range<Int>` form) is made with SwiftUI's package initializer,
  which takes how each element's ID is made, as SwiftUI's public
  initializers do for views. `ForEach` is `DynamicMapContent`, whose
  `data` is the collection it was made from.
- Controls are drawn over the map's trailing edge by `mapControls`. The map
  doesn't rotate, pitch or know the user's location yet, so the buttons
  don't move it, and the user's location isn't drawn.

What is still missing:

- About 530 of the symbols the SDK's `_MapKit_SwiftUI.tbd` lists, among
  them the protocol witness tables of the public conformances, as
  `Scripts/check-overlay.sh` reports against it (set `CHECK_ARCH=arm64`
  for an arm64 build).
