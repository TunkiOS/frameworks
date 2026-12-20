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

It is compiled as the module `_MapKit_SwiftUI`:

    OVERLAY_TARGET=arm64-apple-macos15.0 Scripts/build-overlay.sh _MapKit_SwiftUI <output directory>

which writes `libswift_MapKit_SwiftUI.dylib`, installed as
`/usr/lib/swift/libswift_MapKit_SwiftUI.dylib`. The SDK has no headers for
this module, so `include/` holds an empty module map that gives the build
an underlying module to compile over. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator; the map view is an `MKMapView` hosted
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
- Controls are drawn over the map's trailing edge by `mapControls`. The map
  doesn't rotate, pitch or know the user's location yet, so the buttons
  don't move it, and the user's location isn't drawn.

What is still missing:

- The `ForEach` initializers that take map content (`init(_:content:)`,
  `init(_:id:content:)` and the `Range<Int>` form). SwiftUI's `ForEach`
  exposes no public initializer for non-view content, so they cannot be
  written against the SDK as it is; the `MapContent` conformance of
  `ForEach` is there.
- `Scripts/check-overlay.sh` has nothing to compare with: the SDK ships
  neither a `.tbd` nor a `.swiftinterface` for this module, so its exported
  symbols are unchecked.
