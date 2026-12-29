# Spatial

The C interface of Spatial for 64-bit macOS: the 3D points, vectors, sizes,
rectangles, rays, angles, rotations, poses and transforms that RealityKit and
SwiftUI are written over, in double and single precision. It is headers
only, and nothing in it has behavior yet.

On macOS, Spatial is not a framework. Its headers are in
`/usr/include/Spatial`, and `/usr/lib/libSpatial.dylib` exports no symbol:
every function is an inline one, which compiles into the program that calls
it. The headers are kept here, as a framework's, so that the builds find
them the way they find the others (`#include <Spatial/Spatial.h>`,
`import Spatial`). There is no library to build, and so no `Sources`. The
Swift API is the overlay's, in `Overlays/Spatial`.

## What is here

- 34 headers, with the declarations the SDK fixes: 28 structures and unions
  with their layouts and Swift names, 2 enumerations, and 49 constants with
  their values.
- The 721 inline functions, declared once each with their types, parameter
  names, Swift names and availability, and no body.
- `include/Spatial/PlaceholderBodies.h`, which is ours alone: a body that
  stops the program for the 139 functions named in `placeholder-bodies.txt`.
  The Swift overlay's protocol conformances call them (`Point3D`'s
  `isFinite` is `SPPoint3DIsFinite`), so it can't be linked without a body
  for each.
- `SystemModule`, since the SDK's module is a system one.

## What is not

- Any behavior. A program that calls one of the 582 functions that are
  declared only does not link, and one that calls one of the other 139 stops
  there. By header, the functions are:

  | Header | Functions | With a placeholder body |
  |---|---|---|
  | `Structures.h`, `StructuresFloat.h` | 50 | 24 |
  | `StructuresPackedDouble.h`, `StucturesPackedFloat.h` | 24 | 0 |
  | `SPAngle.h`, `SPAngleFloat.h` | 38 | 0 |
  | `SPRotationAxis3D.h`, `SPRotationAxis3DFloat.h` | 10 | 0 |
  | `SPRotation3D.h`, `SPRotation3DFloat.h` | 46 | 0 |
  | `SPAffineTransform3D.h`, `SPAffineTransform3DFloat.h` | 79 | 28 |
  | `SPProjectiveTransform3D.h`, `SPProjectiveTransform3DFloat.h` | 83 | 28 |
  | `SPPoint3D.h`, `SPPoint3DFloat.h` | 45 | 15 |
  | `SPVector3D.h`, `SPVector3DFloat.h` | 58 | 0 |
  | `SPSize3D.h`, `SPSize3DFloat.h` | 46 | 18 |
  | `SPRect3D.h`, `SPRect3DFloat.h` | 84 | 23 |
  | `SPRay3D.h`, `SPRay3DFloat.h` | 43 | 3 |
  | `SPPose3D.h`, `SPPose3DFloat.h` | 39 | 0 |
  | `SPScaledPose3D.h`, `SPScaledPose3DFloat.h` | 44 | 0 |
  | `SPSphericalCoordinates3D.h`, `SPSphericalCoordinates3DFloat.h` | 6 | 0 |
  | `SpatialTypeConversion.h` | 26 | 0 |

- Function-like macros: `SPATIAL_SWIFT_NAME`, `_sp_almost_equal`,
  `_sp_almost_equal_tolerance`, `_sp_is_orthogonal`.
- The declarations for iOS and the other systems: only the macOS interface
  is read.

## Writing the headers again

`include` is generated, and is not edited by hand:

```sh
Frameworks/Spatial/generate.py
```

It runs `Scripts/scaffold-framework.py` over the SDK's `usr/include/Spatial`
and adds what that script leaves out, the inline functions. The SDK's
headers are parsed with the function bodies skipped, and only what the
parser reports of each declaration is printed. Two things are ours: a
header that names a fixed-width integer type includes `<stdint.h>` itself,
and the placeholder bodies above.

When a function gets its behavior, its body is written by hand, from a spec
of our own (AGENTS.md, Section 3), and its name leaves
`placeholder-bodies.txt`.

## Checking

```sh
Frameworks/Spatial/generate.py --check
```

compares the declarations of these headers with the SDK's, for arm64 and
x86_64, as the scaffold check does for a framework (`check-scaffold.py`,
which can't find Spatial by itself, since the SDK has no such framework).
Structures, unions and enumerations are compared; functions are not, because
the check leaves inline ones out.
