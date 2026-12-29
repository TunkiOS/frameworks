# CoreVideo

An implementation of [Core Video](https://developer.apple.com/documentation/corevideo): the pictures that cameras, decoders and players
hand on, the pools they come from, and what draws them. It exports the public C interface of the system's library for 64-bit macOS, and
builds for Mac Catalyst and iOS too.

## What works

- **Pixel buffers** in 71 formats, in the program's own memory or in an IOSurface, from a program's bytes or from a surface. Rows, planes,
  borders, sizes and headers are laid out as the system lays them out.
- **Pools**, which use memory again, forget what wasn't used for a while, and stop at a threshold.
- **Attachments**, and what they say of a picture: its clean aperture, display size and color space.
- **Format descriptions**, those of the program too, and the joining and checking of attributes.
- **Metal** textures and buffers, and on macOS **OpenGL** textures, that share the memory of a picture.
- **Display links**, which count the refreshes of a display on a thread of their own.

The rules are in the module `CoreVideoPrivate`, which needs no Apple framework: layouts, formats, attributes, color code points, geometry,
profiles, pools and clocks. The sources here give them the C interface.

## What is different

- The compressed formats, those only a graphics processor reads, aren't there: of the 294 formats of macOS 27.0, 223 are missing.
  `CVIsCompressedPixelFormatAvailable` answers no for every one.
- The descriptions of the standard formats have no `FillExtendedPixelsCallback`. The borders are filled nonetheless.
- What is attached to a buffer isn't written to its surface.
- A Metal buffer is as long as the memory of its surface, in whole pages.
- `CVOpenGLBufferCreate` fails, as it does on macOS 27.0.
- An OpenGL texture of a picture in 4:2:2 is a copy.
- The period of a display link is that of the display's mode, not a measured one.
- `CFCopyDescription` tells less of an object, and the profiles of color spaces without a name of their own don't name the matrix.

## Swift API

The system's library has Swift API too (`CVReadOnlyPixelBuffer`, `CVMutablePixelBuffer`, the attributes and attachments of buffers as
Swift values), which VideoToolbox, AVFoundation's overlay and QTKit name. `Sources/Overlay/Declarations.swift` has its declarations: it
was generated from the SDK's module interface by `Scripts/stub-interface.py`, and every body in it stops the program until the behavior
is written. `Sources/Overlay/AttachmentValues.swift` was written by hand: the interface lists the standard types that are values of
attachments without the two members a conformance needs, and each gets them there, as placeholders outside the public interface.

This part is built over this repository's sysroot only (the `OverlayOverSysroot` file). On a Mac the SDK's ImageIO overlay imports
CoreVideo again, which keeps Swift from compiling a module of that name over these headers; there the framework is built without its
Swift API, as before, and exports the C interface alone.

`Scripts/check-overlay.sh` against the SDK's stub reports 378 of its 1,704 Swift symbols missing from the library built over the
sysroot: members and conformances the interface does not list.

## Tests

`Private/Tests` tests the rules, and `Tests/main.m` the public interface. The latter holds for the system's framework too:

```sh
swift test --filter CoreVideoPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreVideo
clang -fobjc-arc Frameworks/CoreVideo/Tests/main.m -framework CoreVideo -framework Foundation -o .build/core-video-tests
Scripts/check-scaffold.py CoreVideo
```

The numbers were observed on macOS 27.0, through the public interface.
