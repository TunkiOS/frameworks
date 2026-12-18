# SceneKit

The Swift overlay of the `SceneKit` module: `SCNFloat`, the conversions
between `SCNVector3`/`SCNVector4`/`SCNMatrix4`, simd's vectors and matrices
and `CATransform3D`, geometry sources and elements from Swift arrays,
bounding volumes as tuples, `SCNSceneSource.entryWithIdentifier(_:withClass:)`
and `SCNVector3`/`SCNVector4` (and, off macOS, `SCNMatrix4`) bridged to
`NSValue`. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own, written from the API in the SDK's
`SceneKit.swiftinterface` and checked against its declarations.

It is compiled as the module `SceneKit` over the SDK's Objective-C headers,
as Apple builds its overlays:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh SceneKit <output directory>

which writes `libswiftSceneKit.dylib`, installed as
`/usr/lib/swift/libswiftSceneKit.dylib`. It builds for macOS (x86_64 and
arm64), iOS (arm64) and the iOS simulator (x86_64); `SCNFloat` is `CGFloat`
on macOS and `Float` elsewhere, and `SCNMatrix4` is `CATransform3D` on macOS.

`SCNGeometryElement(indices:primitiveType:)` counts its primitives from the
indices: three per triangle, one per point, two per line, count - 2 for a
strip, and for polygons the number n of leading vertex counts that add up
to the indices after them.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftSceneKit.tbd`. What it still lacks:

- the initializing entry points (`fc`) of the convenience initializers of
  `SCNGeometrySource` (`vertices:`, `normals:`, `textureCoordinates:`) and
  `SCNGeometryElement` (`indices:primitiveType:`), which Swift doesn't emit
  for convenience initializers; the allocating ones programs call are there.
