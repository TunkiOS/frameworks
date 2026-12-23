# GLKit

[GLKit](https://developer.apple.com/documentation/glkit): vectors, matrices and quaternions for OpenGL, stacks of matrices, and
textures from pictures.

## Layout

- `include/GLKit`: the declarations the SDK fixes.
- `Private/Sources/GLKitPrivate`: matrices, rotations, vertex formats, and the pixels of pictures. It builds on Linux.
- `Sources`: the C functions and classes. OpenGL, Image I/O and AppKit are the system's.

## Behavior

The tests expect what Apple's GLKit does, and pass with it too. These are different on purpose:

- What errors say. Their domains and codes are the same.
- A matrix that has no inverse is told from one that has. Apple's often returns large numbers for it.
- Every image can become a texture. Apple's takes only those with alpha or nothing in the first byte.
- Colors of an image that are multiplied by alpha already aren't multiplied again.

## Not implemented

- The effects and their properties (`GLKBaseEffect` and the others), and meshes from Model I/O (`GLKMesh` and its buffers): each
  method stops the program (`Sources/Placeholders.m`).
- Inline functions, which compile into the program: programs that are built with these headers lack `GLKMatrix4Multiply`,
  `GLKVector3Make` and the others.
- Images of asset catalogs in other sizes, and compressed textures in PVR files.
- iOS, with `GLKView` and `GLKViewController`, which need OpenGL ES.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh GLKit
swift test --filter GLKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GLKit .build/scaffolds/GLKit
Scripts/check-scaffold.py GLKit
```
