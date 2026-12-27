# GLKit

[GLKit](https://developer.apple.com/documentation/glkit): vectors, matrices and quaternions for OpenGL, stacks of matrices,
textures from pictures, and on iOS a view that is drawn with OpenGL ES and a controller that draws it again and again.

## Layout

- `include/GLKit`: the declarations the SDK fixes.
- `Private/Sources/GLKitPrivate`: matrices, rotations, vertex formats, and the pixels of pictures. It builds on Linux.
- `Sources`: the C functions and classes. OpenGL, Image I/O, AppKit and UIKit are the system's. On iOS and Mac Catalyst, OpenGL ES is this
  repository's [OpenGLES](../OpenGLES).

## Behavior

The tests expect what Apple's GLKit does, and pass with it too. These are different on purpose:

- What errors say. Their domains and codes are the same.
- A matrix that has no inverse is told from one that has. Apple's often returns large numbers for it.
- Every image can become a texture. Apple's takes only those with alpha or nothing in the first byte.
- Colors of an image that are multiplied by alpha already aren't multiplied again.
- On iOS, pictures with 16 bits for a channel are loaded with 8. Apple's doesn't take them.
- A view whose size changed gets a new framebuffer the next time it is bound or drawn.

macOS 27.0 has Apple's GLKit for Mac Catalyst, although the SDK doesn't, and the tests of the loader and the view pass when they are
linked to it. Its controller draws nothing without a window: when frames are drawn, and what the times say, follows the documentation
and wasn't compared.

## Not implemented

- The effects and their properties (`GLKBaseEffect` and the others), and meshes from Model I/O (`GLKMesh` and its buffers): each
  method stops the program (`Sources/Placeholders.m`).
- Most inline functions, which compile into the program. The headers have `GLKVector2Make`, `GLKVector3Make`, `GLKVector4Make`,
  `GLKMatrix3Make` and `GLKMatrix4Make`; programs that are built with them lack `GLKMatrix4Multiply` and the others.
- Images of asset catalogs in other sizes, and compressed textures in PVR files.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
Scripts/test-implemented-framework.sh GLKit
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh GLKit
swift test --filter GLKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GLKit .build/scaffolds/GLKit
Scripts/check-scaffold.py GLKit
```
