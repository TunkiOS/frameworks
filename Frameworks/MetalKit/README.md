# MetalKit

[MetalKit](https://developer.apple.com/documentation/metalkit): a view to draw in with Metal, textures from pictures, and the
meshes of Model I/O in Metal's buffers.

## Layout

- `include/MetalKit`: the declarations the SDK fixes, and the names that Swift has for some of them (`MetalKit.apinotes`).
- `Private/Sources/MetalKitPrivate`: what needs neither Objective-C nor Metal: matching vertex and pixel formats, giving out room
  in a zone, the size of drawables, changing the bytes of pictures, and reading PVR files. It builds on Linux.
- `Sources`: the classes and functions.
- Metal, Model I/O, Image I/O and AppKit are the system's.

## Behavior

The tests expect what Apple's MetalKit does, and pass with it too. What the documentation doesn't say is marked `QUIRK:` in the
sources.

These are different on purpose:

- What errors say. Their domains, codes and keys are the same.
- A zone never gives out room that a buffer still has. Apple's can, once a buffer between others is gone.
- An empty list of buffers or a zone of no bytes doesn't stop the program.

## Not implemented

- Texture sets of asset catalogs. An image of a bundle is loaded by its name, but its mipmaps and variants aren't.
- KTX files, and PVR files of version 2 or with other formats than RGBA8, BGRA8, R8 and compressed ones.
- iOS and Mac Catalyst: the headers and the view are the ones of macOS.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MetalKit
swift test --filter MetalKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MetalKit .build/scaffolds/MetalKit
Scripts/check-scaffold.py MetalKit
```
