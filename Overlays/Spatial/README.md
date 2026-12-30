# Spatial

The Swift overlay of the `Spatial` module: the Swift API of its C types
(`Point3D`, `Vector3D`, `Size3D`, `Rect3D`, `Ray3D`, `Angle2D`,
`Rotation3D`, `Pose3D`, `ScaledPose3D`, `AffineTransform3D`,
`ProjectiveTransform3D`, `SphericalCoordinates3D`, and the `Float` form of
each), the protocols they conform to (`Primitive3D`, `Translatable3D`,
`Rotatable3D`, `Scalable3D`, `Shearable3D`, `Volumetric`...) and the
coordinate spaces. RealityFoundation and SwiftUICore are written over it.

Nothing in it has behavior yet. `Sources/Declarations.swift` was generated
from the SDK's module interface by `Scripts/stub-interface.py`:

    Scripts/stub-interface.py "$(xcrun --sdk macosx --show-sdk-path)/usr/lib/swift/Spatial.swiftmodule/arm64e-apple-macos.swiftinterface" > Overlays/Spatial/Sources/Declarations.swift

It keeps the module's declarations (its binary interface), each with a
placeholder body that stops the program until the behavior is written. The
generated output compiles as it is, and no hand change was made to it. The
SDK's interface for x86_64 has the same declarations.

It is compiled as the module `Spatial` over the C headers of the same name:
the SDK's on a Mac, and `Frameworks/Spatial` where there is no SDK.

    OVERLAY_TARGET=arm64-apple-macos26.0 Scripts/build-overlay.sh Spatial <output directory>

which writes `libswiftSpatial.dylib`, installed as
`/usr/lib/swift/libswiftSpatial.dylib`. It builds for macOS (x86_64 and
arm64), iOS, the iOS simulator and Mac Catalyst.

`swiftc-flags` gives it the `_swift_FORCE_LOAD_$_swiftSpatial` symbol
programs built against the overlay reference.

The types' members that the C headers give (`Point3D.isFinite` is
`SPPoint3DIsFinite`, by its Swift name) are inline C functions, which are
not written either; see `Frameworks/Spatial`. The overlay's protocol
conformances call some of them, and those have placeholder bodies there.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftSpatial.tbd`, which has 2,050 Swift symbols. For arm64 and x86_64
alike, it exports nothing the SDK's does not, and lacks 6, of a member the
interface does not list:

- the requirement `CoordinateSpace3D.coordinateSpaceID` (`String?`, read
  only): its dispatch thunk, its method descriptor, and the getter and the
  property descriptor of its default implementation;
- `WorldReferenceCoordinateSpace.coordinateSpaceID`: the getter and the
  property descriptor.
