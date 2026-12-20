# SpriteKit

Status: shared Swift module only. The Objective-C headers and the `@objc
@implementation` classes are not written yet, so the ABI coverage gate is open.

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

`Package.swift` points at swift-sprite's `spritekit-engine` branch, which adds
the engine pieces this needs (node owner and tree hook, `ScenePresenter`,
`Transition`, hit routing). Push that branch, or switch the dependency to
`master` once it is merged, before building elsewhere.

## Not done

- Headers and native classes for the 43 SDK headers (about 930 declarations).
- Documented export manifest comparison (`Scripts/check-framework-abi.sh`).
- Lazy textures and a resource locator in the engine.
- Perry's provider still carries its own engine; moving it onto
  `SpriteKitPrivate` and swift-sprite is a separate Perry change.

The API is based on the public SDK declarations. Behavior comes from the
public documentation, the engine's own measured tests and the original Perry
provider.
