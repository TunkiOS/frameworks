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

## Object primitives

The native framework includes NSIndexPath, NSNull and NSUUID. NSIndexPath stores its
index paths, lexicographic comparison, range operations and archive byte
encoding in FoundationPrivate. NSNull provides an immutable singleton. NSUUID uses a portable 128-bit value
for parsing, formatting, byte order, comparison and secure archive conversion.
The common copying and coding protocols and comparison-result declarations
form part of the Objective-C interface.

`Scripts/test-foundation-core-objects.sh` exercises SDK-compiled class
factories, copying, comparisons, index extraction, and a keyed archive round
trip. The test uses host NSString, NSData, and NSCoder implementations until
those foundational classes are implemented here.

## Value boxing and Objective-C layouts

NSValue copies C values according to their Objective-C type encodings. The
shared FoundationPrivate layout parser and boxed value storage cover primitive
values, arrays, structures, unions, and pointers. The native framework exports
`NSGetSizeAndAlignment`, the standard NSValue constructors and accessors, and
NSRange and macOS/Catalyst geometry boxing methods. Range and geometry keyed
archives follow the SDK's observed field representation. Arbitrary C-value
archives use the portable boxed representation and have not been verified
against the host's unkeyed archive behavior.

`Scripts/test-foundation-values.sh` tests SDK-compiled value construction,
extraction, invalid buffer sizes, pointer values, geometry and keyed archives
with the host coder.

## Numeric objects

NSNumber provides the scalar constructors and accessors, type encodings,
comparison, equality, string formatting, numeric boxing, and the decimal
representation category. FoundationPrivate shares numeric conversions and
decimal mantissa conversion. The SDK-compiled test in
`Scripts/test-foundation-numbers.sh` compares the public constructors,
extraction methods, locale formatting, and decimal representation and
exercises secure coding with the host coder. The replacement's keyed archive
round trip uses its own representation; SDK archive interoperability
remains to be implemented.

## Decimal arithmetic

FoundationPrivate implements the fixed 20-byte decimal layout, 128-bit
coefficient arithmetic, exponent alignment, rounding, formatting, and
calculation status codes. The native framework exports NSDecimal copying,
compaction, comparison, normalization, arithmetic, powers, and localized
string conversion. `Scripts/test-foundation-decimal.sh` compares these
functions with the SDK for ordinary and extreme values. The native NSDecimalNumber class and NSDecimalNumberHandler share the
portable arithmetic, expose decimal object factories, localized conversion,
thread-local default behavior and calculation exceptions, and read the
observed SDK keyed archive fields. `Scripts/test-foundation-decimal-numbers.sh`
checks SDK class clients and archives. The NSScanner decimal category and
remaining Foundation classes are pending.

## ABI status

The current implementation covers the standalone range and geometry functions, constants, inline
helpers, NSIndexPath, NSNull, NSUUID, NSValue, NSNumber, NSDecimalNumber and its behavior handler. The remaining NSCoder geometry
categories, `NSString`, other Foundation classes, protocols, functions, data
symbols and Swift overlays
remain to be implemented. This framework is not yet suitable as a general
replacement for Foundation. The Private product is independent of the native
Objective-C runtime.

The signatures and layouts are based on the current macOS, iOS and Mac Catalyst
SDK declarations. The behavior is based on public API observations and original
portable Swift code.
