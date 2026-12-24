# ModelIO

3D assets: meshes, materials, textures, lights, cameras, animation, skeletons and voxels, read from files, made and changed by a
program, and written again.

## Layout

- `include/ModelIO`: the declarations the SDK fixes, and the names that Swift has for some of them (`ModelIO.apinotes`).
- `Private/Sources/ModelIOPrivate`: values and keys as a program passes them, copies of transforms, cube maps, the shape of a lens's
  blur, and the table that keeps one object for each of the engine's. It builds on Linux.
- `Sources`: the classes, in Swift. The three asset resolvers are in Objective-C, because their methods can answer nil where the
  headers don't say so.
- The engine is [swift-scene](https://github.com/PureSwift/swift-scene) (MIT): its `SceneCore` and `SceneModel` products read and
  write the files and work on the meshes. They are linked into `ModelIOPrivate`.

## Behavior

- Reads and writes the formats the engine knows. `canImportFileExtension:` and `canExportFileExtension:` say which.
- Meshes are made, laid out again, subdivided, unwrapped, and given normals and tangents. They work in the buffers of the program's
  own allocator.
- Ambient occlusion and light maps are baked into vertices or textures, and light probes are placed and baked.
- Textures come from files, texels, noise, gradients, skies and normal maps. Irradiance cube maps have a level for each roughness.
- Changing an animated value, a skeleton's transforms or a transform stack through its objects changes the asset.

## Not implemented

- `-writeToURL:type:` writes PNG, whatever the type.
- Irradiance cube maps are close to Apple's and not equal: Apple's are one row off, and the roughness of its levels isn't
  documented.
- Mip levels are only made for textures with four 8-bit channels. The levels of others are zero.
- Mac Catalyst and iOS: the headers are the ones of macOS.
- Exports that no public header declares, but `MDLMeshBufferAllocatorDefault`, an allocator like
  `MDLMeshBufferDataAllocator` (`Sources/DefaultAllocator.swift`). The Swift overlay is apart, in `Overlays/ModelIO`.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh ModelIO
swift test --filter ModelIOPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ModelIO .build/scaffolds/ModelIO
Scripts/check-scaffold.py ModelIO
```
