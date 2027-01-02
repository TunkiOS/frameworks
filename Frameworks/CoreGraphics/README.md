# CoreGraphics

`CoreGraphicsPrivate` is a portable Swift package product. Its affine matrix
operations use generic floating-point coefficients, independent of the native
C structures and Objective-C runtime.

Not all that the headers declare is written. The rest stops the program when it
is called; "ABI status" below lists it.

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
paths, clipping and immutable image snapshots. Bitmap rendering supports RGB
color spaces. The renderer dependency is pinned to Silica 3.3.0.

## Path geometry

Native paths use the portable Silica path value. The path APIs include creation,
copying, mutable edits, transforms, bounds, containment, element traversal,
boolean operations, subdivision, dashing and stroking. Drawing contexts can
copy or append paths and use them for drawing, clipping and hit testing.

## Color spaces and data providers

Native color spaces and providers use portable color space descriptors, ICC
profile storage and data-provider storage. The C interfaces cover named,
device, indexed, pattern and calibrated spaces, ICC profile data, property
lists and direct and sequential data providers with callback ownership.
The graphics object types expose distinct Core Foundation type identifiers.
Generated RGB and grayscale profiles approximate the published color space
primaries and transfer functions. Full color conversion, profiles for all
named spaces, Lab calibration, network URL providers and platform color space
creation remain incomplete.

## Color values and patterns

The native color interface and provider adapter share immutable `ColorValue`
components, HDR content headroom, and basic gray/RGB/CMYK model conversion.
The `CGColor` and `CGPattern` headers and documented exports include constant
colors, pattern state and callback ownership, color equality, and copying.
Bitmap contexts retain their selected fill and stroke color spaces across
saved drawing states and accept color objects and component arrays.
Color matching uses model conversion and indexed palettes. ICC-aware matching
and native pattern tiling remain incomplete.

## Gradients, functions and shadings

The documented CGGradient, CGFunction and CGShading interfaces include HDR
headroom, reference lifetimes, function input and output bounds, axial and
radial geometry, and independent extension flags. CoreGraphicsPrivate contains
the gradient values, callback storage and shading sampling. Bitmap rendering
uses Silica's gradient drawing with Onyx2D. Shadings are sampled when drawn;
exact continuous callback rendering and ICC-aware color interpolation remain
incomplete.

## Bitmap images

The CGImage C header and exports cover raw image and mask creation, copying,
cropping, data-provider ownership, decode arrays, rendering intent, color-space
interpretation, PNG loading, alpha and bitmap information, and HDR metadata.
Bitmap-context snapshots retain their original row stride and byte layout.
CoreGraphicsPrivate exposes image layouts, shared RGB conversion, mask coverage,
the Onyx2D PNG decoder, and HDR metadata for both native and provider adapters.

The current renderer converts images to premultiplied eight-bit RGBA. PNG
decoding uses that backend, so higher-precision PNG samples and hidden color
under zero alpha are not preserved. JPEG decoding uses swift-jpeg for gray, RGB
and CMYK samples. Extended-range statistics are approximated from raw samples; calibrated
HDR transfer functions, embedded tone-mapping metadata, special packed
RGBCIF10 rendering, and mask resampling remain incomplete.

## Fonts and text

All functions and constants `CGFont.h` declares are exported. `GraphicsFont`
reads names, measures, glyph names, axes and tables itself, and outlines with
[swift-text](https://github.com/PureSwift/swift-text)'s reader, which needs no
other library. `FontIndex` finds the machine's fonts by their names, which it
reads once.

Contexts have the text matrix and position, font, size, spacing and drawing
mode, and all the functions that show glyphs and text, those the SDK
deprecates included. Glyphs are filled, stroked and clipped to as paths.

What differs:

- A variable font that was moved along its axes has the names of where it is,
  but its measures, advances and outlines are those it has by default. Core Text draws
  the right ones, as it makes them itself.
- Fonts have no PostScript subsets or encodings: those functions say so.
- `CGFontCreateWithPlatformFont` gives nothing.
- What is set about smoothing and positions between pixels changes nothing.
- A font too old to say how tall its letters are has them measured, which for
  fonts without letters, such as Webdings, isn't what the system gives.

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
- `Scripts/test-coregraphics-color-spaces.sh` compares color spaces, provider
  callback lifetimes and Core Foundation type identifiers against SDK behavior.
- `Scripts/test-coregraphics-color-values.sh` checks color component ranges,
  pattern ownership, HDR headroom and drawing color state.
- `Scripts/test-coregraphics-gradients.sh` verifies gradient creation, extension
  flags, shading drawing and callback ownership against the public SDK.
- `Scripts/test-coregraphics-images.sh` verifies image layout, data-provider lifetime,
  crop and snapshot bytes, mask drawing, PNG decoding and HDR metadata against
  the SDK and standalone framework.
- `Scripts/test-coregraphics-text.sh` runs the same program about fonts and text
  against the system and the standalone framework.
- `Scripts/test-coretext-coregraphics.sh` draws text with this repository's Core
  Text over this framework, and with the system's two.
- `Scripts/test-coregraphics-options.sh` compares the keys and values of options
  (PDF contexts and outlines, tone mapping, high dynamic range) with the system's.
- The released dependency graph and path and bitmap tests have been verified
  on arm64 macOS.

## The library for Linux

`Scripts/build-coregraphics-32.sh` builds Core Graphics for Linux: for 32-bit i386
and ppc, for loaders that run 32-bit Mac programs on ELF libraries, and for the
machine's own x86_64 or aarch64. The functions are
those of Silica's C library (`libSilicaCoreGraphicsABI.so`), drawn in Swift, which
`libCoreGraphics.so` needs, so a program finds them through it. `Sources32` adds
what ties them to Core Foundation:

- each object is a Core Foundation one, of its own type, that `CFRetain`,
  `CFRelease`, `CFEqual` and `CGPathRetain` and the like all work on;
- strings, arrays, dictionaries and data are Core Foundation's;
- the constant strings, which Silica's library can't have.

What Silica's library doesn't have isn't there: PDF documents, displays, events
and window lists among them. Colors aren't matched: Generic RGB is sRGB.

```sh
Scripts/build-hitoolbox-32-swift.sh i386
Scripts/build-coregraphics-32.sh i386
Scripts/test-coregraphics-32.sh i386
```

The 64-bit library needs no Swift SDK and no build before it:

```sh
Scripts/build-coregraphics-32.sh x86_64
Scripts/test-coregraphics-32.sh x86_64
```

`Tests/Load32.c` is the test. What it expects is what the same program, built for
64 bits, finds in macOS 27.0.1's library.

## ABI status

This is an incremental implementation, not yet a general replacement for
CoreGraphics. The headers do not declare all of it yet: a good hundred functions
that Swift sees in the SDK's are missing, among them display bounds and capture,
window lists, event taps, moving the pointer and conic gradients. Every function and
constant that the headers declare and macOS exports has a symbol, but these 134
functions only stop the program (`Sources/Placeholders.m`):

- contexts: blend modes, line caps, joins, dashes and miter limits, flatness,
  interpolation quality, rendering intent, shadows, transparency layers, pattern
  phase, pages, flushing, resetting the clip, clipping to rectangles and to a mask,
  filling several rectangles, ellipses, stroking a rectangle with a width and line segments,
  tiled images, tone mapping, and adaptive bitmap contexts;
- layers (`CGLayer`), data consumers and rendering buffer providers;
- PDF: contexts, documents, pages, objects and structure elements;
- displays and their modes, and events and their sources.

`Scripts/coregraphics-placeholders.py` writes that file again from the headers, the
SDK's `.tbd` and a built framework. Seventeen functions that macOS exports and no
header declares, which SwiftUICore and RenderBox bind, exist only so that those
load (`Sources/PrivatePlaceholders.c`): nothing states what they take or return,
and each stops the program. ICC color conversion, more image formats,
pattern tiling and compatibility with the Swift overlay also remain.
`CGContextGetBaseCTM` and `CGContextSetBaseCTM`, which UIKit looks up by name for
shadows and patterns, are not there either, and no header declares them.
