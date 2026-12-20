# CoreGraphics

`CoreGraphicsPrivate` is a portable Swift package product. Its affine matrix
operations use generic floating-point coefficients, independent of the native
C structures and Objective-C runtime.

The first part of the standalone framework implements the public affine
transformation ABI. It exports the identity constant, creation, composition,
inversion and equality functions, point/size/rectangle transforms and the
component decomposition and composition functions. The header types match the
SDK layouts on supported 64-bit targets.

## Verification

- `Scripts/test-coregraphics-affine.sh` builds a standalone framework and checks
  its exports using an SDK-compiled client, with comparisons against the public
  system API.
- `swift test --filter CoreGraphicsPrivateTests` tests the shared implementation.
- The framework builds for macOS, iOS, iOS simulator and Mac Catalyst.

## ABI status

This is an incremental implementation. All declarations in
`CGAffineTransform.h` have a corresponding exported symbol. The geometry
header currently provides the structure types and inline construction helpers
needed by affine functions. Remaining rectangle operations, geometry constants,
dictionary representations and the rest of CoreGraphics (including paths,
colors, contexts, images, fonts, PDF and display services) are pending. The
standalone framework is not yet a general replacement for CoreGraphics.
