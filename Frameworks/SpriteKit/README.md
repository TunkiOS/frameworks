# SpriteKit

Status: first native slice. `SKTransition` and its direction enum are declared
in `include/SpriteKit` and implemented in Swift with `@objc @implementation`
over `SpriteKitPrivate`. The rest of the framework is not written, so the ABI
coverage gate is open.

`SpriteKitPrivate` is a direct SwiftPM library product that builds on
[swift-sprite](https://github.com/PureSwift/swift-sprite) (MIT): its scene
graph, physics, transitions, scene presenter and hit routing do the work, and
this module holds the SpriteKit-specific values and decisions that both
adapters (the native framework and Perry's provider) would otherwise each
write: the SDK's numeric codes and how they map to engine types.

## Contents

- `TransitionStyle` and `TransitionDirectionCode`: a transition's style,
  duration and pause flags, converted to the engine's `Transition`. Direction
  codes follow the SDK's declaration order (up, down, right, left).
- `TileAdjacency`, `TileRule` and `TileRuleResolver`: the eight-neighbour
  adjacency bits for grid tile sets and the choice of a group's rule, which
  requires the filled neighbours to match a rule's pattern exactly.

## Dependencies

`Package.swift` builds on swift-sprite's `master`, which has the engine pieces
this needs (node owner and tree hook, `ScenePresenter`, `Transition`, hit
routing).

## Verification

- `Scripts/test-spritekit.sh` builds the framework for macOS and runs a Swift
  program and a separately compiled Objective-C client against it (class
  identity, method encodings, `NSCopying`, enum values).
- `Scripts/check-framework-abi.sh SpriteKit arm64-apple-macos15.0
  .build/framework-tests/SpriteKit.framework` compares against the SDK: the
  `SKTransition` declarations and its class and metaclass exports match, with
  no mismatches. 929 declarations and 94 documented exports are still missing.
- `swift test --filter SpriteKitPrivateTests` tests the shared module.

## Not done

- Headers and native classes for the other 42 SDK headers (about 930
  declarations). `SKTransition` filter transitions keep their `CIFilter` and
  cross-fade, as the engine has no Core Image.
- Other targets: only arm64 macOS has been checked.
- Lazy textures and a resource locator in the engine.
- Perry's provider still carries its own engine; moving it onto
  `SpriteKitPrivate` and swift-sprite is a separate Perry change.

The API is based on the public SDK declarations. Behavior comes from the
public documentation, the engine's own measured tests and the original Perry
provider.
