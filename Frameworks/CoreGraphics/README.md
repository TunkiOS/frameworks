# CoreGraphics

`CoreGraphicsPrivate` is a portable Swift package product. Its affine matrix
operations use generic floating-point coefficients, independent of the native
C structures and Objective-C runtime.

The first part of the standalone framework implements the public affine
transformation ABI. It exports the identity constant, creation, composition,
inversion and equality functions, point/size/rectangle transforms and the
component decomposition and composition functions. The header types match the
SDK layouts on supported 64-bit targets.

## Rectangle geometry

The standalone rectangle, point and size C functions and constants are
implemented, including null and infinite rectangles, signed extents,
edge-touching intersections, containment, division, and dictionary
representations. Rectangle calculations live in CoreGraphicsPrivate and are
used by the provider adapter.

## Bitmap rendering

`BitmapContext` uses Silica's Onyx2D renderer. `BitmapStorage` synchronizes
caller-owned or allocated 32-bit RGB buffers, preserving row padding and
supporting premultiplied or skipped alpha in default, big-endian and little-endian
byte orders. Native context functions expose bitmap creation, drawing state,
paths, clipping and immutable image snapshots. Public color spaces currently
support device RGB. The renderer dependency is pinned to Silica 3.2.1.

## Path geometry

Native paths use the portable Silica path value. The path APIs include creation,
copying, mutable edits, transforms, bounds, containment, element traversal,
boolean operations, subdivision, dashing and stroking. Drawing contexts can
copy or append paths and use them for drawing, clipping and hit testing.

## Verification

- `Scripts/test-coregraphics-affine.sh` builds a standalone framework and checks
  its exports using an SDK-compiled client, with comparisons against the public
  system API.
- `swift test --filter CoreGraphicsPrivateTests` tests the shared implementation.
- `Scripts/test-coregraphics-bitmap.sh` tests the bitmap C ABI with an SDK-compiled
  macOS client, including direct writes, row padding and image snapshots.
- `Scripts/test-coregraphics-geometry.sh` compares the native geometry exports
  against SDK behavior.
- `Scripts/test-coregraphics-path.sh` runs the same path and context fixture
  against the system and the standalone implementation.
- The released dependency graph and path and bitmap tests have been verified
  on arm64 macOS.

## ABI status

This is an incremental implementation. All declarations in
`CGAffineTransform.h` have a corresponding exported symbol. The geometry header provides rectangle operations, constants and dictionary
representations. All documented CGPath function exports are present. Additional
color-space and image formats, CF type integration, drawing state, fonts, PDF,
display services and Swift overlay compatibility remain pending. The
standalone framework is not yet a general replacement for CoreGraphics.
