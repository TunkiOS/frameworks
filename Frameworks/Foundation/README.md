# Foundation

Foundation is being implemented in dependency order. `FoundationPrivate` is
available as a portable Swift package product. The standalone framework can be
built with `Scripts/build-implemented-framework.sh Foundation`.

## Range operations

The public `NSRange` structure has two unsigned, pointer-width fields. The
inline range constructors and predicates are exposed by `NSRange.h`. The four
out-of-line functions are exported with the SDK's C calling convention:

- `NSUnionRange`, `NSIntersectionRange`
- `NSStringFromRange`, `NSRangeFromString`

The arithmetic and text representation live in `FoundationPrivate`. The native
adapter uses the Objective-C string interface to exchange UTF-16 and UTF-8 text
with the caller. It requires a working `NSString` class at runtime.

`Scripts/test-foundation-range.sh` exercises the native exports in an
SDK-compiled client, using the host's public NSString API for the string tests.
`swift test --filter FoundationPrivateTests` tests the portable implementation.

## Geometry operations

On macOS and Mac Catalyst, the Foundation geometry structures, constants and
standalone functions use the SDK's CGFloat and rectangle layouts, including
NSRectEdge and NSAlignmentOptions. Geometry operations and text conversion
are in FoundationPrivate. The SDK-compiled comparison in
`Scripts/test-foundation-geometry.sh` exercises the native C interface against
the host Foundation behavior.

## ABI status

The current implementation covers the standalone range and geometry functions, constants, and inline
helpers. The NSValue and NSCoder geometry categories remain outstanding. The `NSValue` range category, `NSString` itself, the other
Foundation classes, protocols, functions, data symbols and Swift overlays
remain to be implemented. This framework is not yet suitable as a general
replacement for Foundation. The Private product is independent of the native
Objective-C runtime.

The signatures and layouts are based on the current macOS, iOS and Mac Catalyst
SDK declarations. The behavior is based on public API observations and original
portable Swift code.
