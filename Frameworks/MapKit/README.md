# MapKit

Maps with annotations and overlays, the geometry of the flat map, and the requests for places and routes.

## Layout

- `include/MapKit`: the declarations the SDK fixes, and the names that Swift has for some of them (`MapKit.apinotes`).
- `Private/Sources/MapKitPrivate`: the projection, distances on the earth, what a view shows, cameras, distances as people say
  them, GeoJSON, tiles, filters and map links. It builds on Linux.
- `Sources`: the classes, in Objective-C, over Core Location and AppKit, or UIKit on iOS and Mac Catalyst. `Platform.m` has the
  few things that views and images do differently there; `Controls.m` and `OverlayViews.m` have the classes that only UIKit's
  MapKit has. `Bridge.swift` connects them to the private module.

## Behavior

- Map views show a region, rectangle or camera, and are moved and zoomed with the mouse, a trackpad, fingers or the controls. The
  camera's range and boundary limit them, and the delegate is told as Apple's tells it.
- Annotations get views from the delegate or the registered classes, which are used again, selected, dragged and put in order.
- Overlays are drawn by their renderers above the color of land: lines, gradients, polygons with holes, circles and tiles.
- A tile overlay loads its pictures from its address or from the program, so a program can bring its own map.
- On iOS a tap selects an annotation, a long press drags one, and a tap on a control at the side of a callout is told to the
  delegate. `MKScaleView`, `MKUserTrackingButton` and `MKUserTrackingBarButtonItem` work outside of the map.
- The overlay views from before there were renderers (`MKPolygonView` and the others) still draw, if the delegate gives them.
- `MKMapItem` opens places and directions with a `maps:` link, for whichever program opens those.
- Archives of cameras, configurations and filters have the same keys as Apple's.

## Not implemented

- The map itself. There is no map data, so land, streets, places, buildings and traffic aren't drawn, and snapshots have one color.
- Services: searches, completions, directions, geocoding, places by identifier and Look Around answer with
  `MKErrorServerFailure`.
- Heading and pitch. A camera keeps them, and the map is always seen from above with north at the top.
- Clusters, and hiding annotation views that collide. The delegate is never asked for a cluster.
- Selection accessories, the user tracking button on the map of the Mac, and animations: changes happen at once.
- `MKMapItem` archives can't be exchanged with Apple's.
- `MKMetersBetweenMapPoints` is the distance on a sphere. Apple's differs from it by up to 0.2% away from the equator.
- Selecting things of the map itself: `selectableMapFeatures` is kept, and no `MKMapFeatureAnnotation` is ever made.
- `MKReverseGeocoder` answers with `MKErrorServerFailure`. Items are dragged as MapKit's own type, a link and text, not as contacts.
- The iOS build is only known to compile. The tests run on macOS and on Mac Catalyst.
- Function-like macros: `MK_CLASS_AVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
Scripts/test-implemented-framework.sh MapKit
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MapKit
swift test --filter MapKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MapKit .build/scaffolds/MapKit
Scripts/check-scaffold.py MapKit
```
