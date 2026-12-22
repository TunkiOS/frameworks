# GameKit

The public C and Objective-C interface of GameKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 50 headers, with the declarations the SDK fixes.
- Placeholders for 42 classes and 0 functions (`Sources/Placeholders.m`).
- 11 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports GameController, GameplayKit, ModelIO, ReplayKit, SceneKit, SpriteKit, as the system's does.

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GameKit .build/scaffolds/GameKit
Scripts/check-scaffold.py GameKit
```
