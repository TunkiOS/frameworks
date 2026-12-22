# SceneKit

The public C and Objective-C interface of SceneKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 41 headers, with the declarations the SDK fixes.
- Placeholders for 66 classes and 12 functions (`Sources/Placeholders.m`).
- 120 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `SCNMatrix4FromMat4`, `SCNMatrix4MakeScale`, `SCNMatrix4MakeTranslation`, `SCNMatrix4ToMat4`, `SCNMatrix4Translate`, `SCNVector3FromFloat3`, `SCNVector3FromGLKVector3`, `SCNVector3Make`, `SCNVector3ToFloat3`, `SCNVector3ToGLKVector3`, `SCNVector4FromFloat4`, `SCNVector4FromGLKVector4` and 3 more.
- Function-like macros: `GLKMatrix4FromCATransform3D`, `GLKMatrix4ToCATransform3D`, `SCN_GL_DEPRECATED`, `SCN_GL_DEPRECATED_IOS`, `SCN_GL_DEPRECATED_MAC`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SceneKit .build/scaffolds/SceneKit
Scripts/check-scaffold.py SceneKit
```
