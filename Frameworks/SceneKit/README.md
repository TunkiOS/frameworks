# SceneKit

3D scenes: nodes with shapes, materials, lights and cameras, moved by actions, animations, constraints and physics, drawn into views,
layers and textures, and read from files.

## Layout

- `include/SceneKit`: the declarations the SDK fixes, and the names that Swift has for some of them (`SceneKit.apinotes`).
- `Private/Sources/SceneKitPrivate`: the points and faces of the built-in shapes, the camera controller's moves, timing, and the
  measures the classes answer with. It builds on Linux.
- `Sources`: the classes, in Objective-C, over functions in Swift that call the engine.
- The engine is [swift-scene](https://github.com/PureSwift/swift-scene) (MIT). It draws, simulates and reads files, and is linked
  into `SceneKitPrivate`.

## Behavior

- The points of the built-in shapes are in the same order as Apple's, except for the chamfered box, the geodesic sphere, the plane
  with round corners, text and drawn shapes.
- Scenes are read from `dae`, `gltf`, `glb`, `obj`, `ply`, `stl`, `3dmf` and `scn` files, and from what Model I/O reads.
- Drawing goes through OpenGL off the screen, and the picture is copied to the view, the layer or the Metal texture.
- What only Apple's library shows, and no document says, is marked `QUIRK:` where it is done.

## Not implemented

- Kept and answered, with no effect on the picture: techniques, programs, tessellation, subdivision, the camera's effects, fog,
  screen-space reflections, light probes, clear coat, displacement, filters, jittering, debug options, statistics, transitions and
  the SpriteKit overlay. A SpriteKit scene as a material's contents isn't drawn.
- Kept, with no effect on the simulation: a cone-twist joint's limits and a body's moment of inertia. When two bodies have
  different restitutions, they bounce by the square of the greater one instead of the product.
- Particle systems don't call handlers or modifiers, and don't vary emission and idle times.
- `scn` files are written as archives that only this library reads. Apple's are read without their animations and skins.
- Animations and skins in `dae` and `gltf` files aren't read: the first pose is.
- JavaScript has no colors, images, values, bounding volumes or Core Animation classes.
- Mac Catalyst and iOS: the headers are the ones of macOS.
- Exports that no public header declares. The Swift overlay is apart, in `Overlays/SceneKit`.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SceneKit
swift test --filter SceneKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SceneKit .build/scaffolds/SceneKit
Scripts/check-scaffold.py SceneKit
```
