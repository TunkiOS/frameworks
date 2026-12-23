# GameplayKit

[GameplayKit](https://developer.apple.com/documentation/gameplaykit): random numbers, agents, entities and components, states,
paths, decisions, strategists, spatial trees, rules and noise, and what ties them to SpriteKit and SceneKit.

## Layout

- `include/GameplayKit`: the declarations the SDK fixes, and the names that Swift has for some of them (`GameplayKit.apinotes`).
- `Private/Sources/GameplayKitPrivate`: everything that needs no Objective-C, which is most of it. It builds on Linux.
- `Sources`: the classes. They keep the program's objects, and call the private module through the functions of `Bridge.swift`.
- It is built on this repository's SpriteKit. AppKit and SceneKit are the system's.

## Behavior

The same as Apple's for the same input, as far as it was compared:

- The numbers of all three seeded random sources, of distributions, and of shuffled arrays.
- How agents move, and the forces of all goals but wandering, which is random, and avoiding polygons.
- Entities, components, states, behaviors, rules, and the order in which each is told of changes.
- Paths, obstacle graphs, and which nodes of a mesh are connected.

These are different on purpose:

- Perlin, billow, ridged and Voronoi noise and turbulence have other values for the same seed. Constants, spheres, cylinders,
  checkerboards and what is done to noise are the same, except for terraces and blended boundaries.
- An agent goes around a polygon on the side that is nearer, whichever way around its corners are listed.
- Quadtrees and octrees find what the documentation says, and a tree's node knows its rectangle or box. Apple's miss much of it.
- Weighted branches of a decision tree are taken in proportion to their weights.
- The rows of tile maps from noise are those of the noise map.

## Not implemented

- Reading decision trees that Apple's tools saved: only those that this framework wrote can be read. Scenes from Xcode's editor
  are untried.
- Nodes keep each other alive while they are connected.
- iOS: it is only known to build.
- Mac Catalyst: the headers are the ones of macOS.
- Exports that no public header declares. The Swift overlay is apart, in `Overlays/GameplayKit`.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh GameplayKit
swift test --filter GameplayKitPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GameplayKit .build/scaffolds/GameplayKit
Scripts/check-scaffold.py GameplayKit
FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh GameplayKit .build/ios
```
