# CoreGraphics

`CoreGraphicsPrivate` is a portable Swift package product. Its affine matrix
operations use generic floating-point coefficients, independent of the native
C structures and Objective-C runtime.

The first part of the standalone framework implements the public affine
transformation ABI. It exports the identity constant, creation, composition,
inversion and equality functions, point/size/rectangle transforms and the
component decomposition and composition functions. The header types match the
SDK layouts on supported 64-bit targets.

## Bitmap rendering

`BitmapContext` uses Silica's Onyx2D renderer. `BitmapStorage` synchronizes
caller-owned or allocated 32-bit RGB buffers, preserving row padding and
supporting premultiplied or skipped alpha in default, big-endian and little-endian
byte orders. Native context functions expose bitmap creation, drawing state,
paths, clipping and immutable image snapshots. Public color spaces currently
support device RGB.

## Verification

- `Scripts/test-coregraphics-affine.sh` builds a standalone framework and checks
  its exports using an SDK-compiled client, with comparisons against the public
  system API.
- `swift test --filter CoreGraphicsPrivateTests` tests the shared implementation.
- `Scripts/test-coregraphics-bitmap.sh` tests the bitmap C ABI with an SDK-compiled
  macOS client, including direct writes, row padding and image snapshots.
- The affine-only revision built on all seven SDK targets. The Onyx2D revision
  has been verified on macOS. Catalyst currently needs a transitive SwiftPM
  deployment-target correction before the cross-platform build can pass.

## ABI status

This is an incremental implementation. All declarations in
`CGAffineTransform.h` have a corresponding exported symbol. The geometry
header currently provides the structure types and inline construction helpers
needed by affine functions. Remaining rectangle operations, geometry constants,
dictionary representations, additional color-space and image formats, CF type
integration, many drawing and path functions, fonts, PDF and display services
are pending. The
standalone framework is not yet a general replacement for CoreGraphics.
