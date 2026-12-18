# GLKit

The Swift overlay of the `GLKit` module: the element subscripts of the
vector, matrix and quaternion types (`GLKMatrix2`, `GLKVector2`,
`GLKMatrix3`, `GLKVector3`, `GLKMatrix4`, `GLKVector4` and
`GLKQuaternion`, via their underlying `_GLK*` structs) and the
`_indexHomogeneousValue` helper they read through. Its declarations are the
module's public API and binary interface, which programs built against the
SDK link to; the code behind them is this project's own, written from a
description of the types' layout (a run of Floats) and checked against the
system's behavior through the public API.

It is compiled as the module `GLKit` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh GLKit <output directory>

which writes `libswiftGLKit.dylib`, installed as `/usr/lib/swift/libswiftGLKit.dylib`.
`swiftc-flags` makes the library force-loadable (`-autolink-force-load`).

It builds for macOS and for iOS (device and simulator).

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftGLKit.tbd`. What it still lacks: the out-of-line copies of
`_indexHomogeneousValue` and of each subscript getter, with their property
descriptors (15 symbols). They are inlinable, so the compiler folds them
into the library and most programs carry their own copies.
