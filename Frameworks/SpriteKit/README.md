# SpriteKit

Status: the native interface is complete for the documented Objective-C API.
All 43 SDK headers are declared in `include/SpriteKit` and implemented with
Swift `@objc @implementation` classes over `SpriteKitPrivate` (plus
`Sources/Constants.m` for what Swift cannot express, below). Only
`SKTransition` has real behavior so far; the other classes return their
documented starting values and do nothing else. Their behavior moves into
`SpriteKitPrivate` and swift-sprite next.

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
  identity and superclasses, method encodings, `NSCopying`, enum values,
  starting values, factories), then builds the SwiftUI overlay and runs a
  client compiled against the SDK's SwiftUI that creates `SpriteView`.
- `Scripts/check-framework-abi.sh SpriteKit <target> <bundle>` reports no
  missing declarations and no mismatches on all seven targets (macOS arm64 and
  x86_64, iOS device, iOS simulator arm64 and x86_64, Mac Catalyst arm64 and
  x86_64). Every class, metaclass and C export the SDK's headers document is
  present. The scan reads the SDK's `SpriteKit.tbd` for the reference (96 documented
  exports, none missing) and the built binary's `nm` for the candidate. The 94
  other SDK exports are not declared in any SDK header (private classes such as
  `SKButtonNode`, and C functions such as `SKGetVersionString`): the deferred
  undocumented-export list.
- `swift test --filter SpriteKitPrivateTests` tests the shared module.

## SwiftUI overlay

The SDK ships `SpriteView` in a separate framework, `_SpriteKit_SwiftUI`
(`Frameworks/_SpriteKit_SwiftUI`, a Swift-only framework over this one and the
SDK's SwiftUI). Its scan on all seven targets has no missing declarations except
the implicit `SpriteView.Body` alias of an opaque type, which cannot be written.
`Scripts/check-framework-abi.sh` folds a `_<Framework>_*` overlay built beside the
framework into the framework's scan, so the SpriteKit scan reports that one
declaration too. It is the only documented declaration left.
It wraps `SKView` and applies its options to it; it inherits the stub behavior
of the classes it uses.

## Notes on the implementation

- Swift imports a factory such as `+[SKUniform uniformWithName:]` as an
  initializer, so it cannot be a Swift class method. Those factories, and the
  `locationInNode:` helpers on `NSEvent` and `UITouch`, are small Objective-C
  categories in `Sources/Constants.m` that forward to the matching initializer.
- `SK3DNode` and the `NSAccessibility` category on `SKNode` are Objective-C:
  their types are SceneKit objects (importing SceneKit into the Swift module
  would load the system SpriteKit) or a weak property in a category.
- The `///` comments in the headers are generated from the declaration names
  and should be rewritten as behavior is implemented.
- `SpriteKit.framework` builds against the SDK's AppKit or UIKit
  (`UsesSDKFrameworks`). Build the Swift package with
  `swift build --target SpriteKit` from a clean `.build/out/Products`: modules
  left there by other frameworks shadow the SDK's.

## Physics, fields and constraints

`SKPhysicsBody`, `SKPhysicsWorld`, `SKPhysicsContact`, the joints, `SKFieldNode`,
`SKRegion`, `SKRange`, `SKConstraint` and `SKReachConstraints` are backed by the
engine's `SpritePhysics` and `SpriteGraph` types. Units were measured through the
public API (150 points to the meter; see `PhysicsUnits`). Known gaps:

- `SKAction.applyTorque` and `applyAngularImpulse` pass their value to the engine
  unscaled, so they are 22 500 times weaker than SpriteKit's; the SKAction mapping
  should multiply by `PhysicsUnits.engineAngular`.
- `SKFieldNode.velocityField(with:)` keeps its texture but has no effect: the engine
  has no field that reads velocities from a texture.
- `SKPhysicsJoint.reactionForce` and `reactionTorque` are in the engine's units.
- `SKPhysicsBody` and `SKRange` do not support archiving yet.

## Not done

- Behavior beyond `SKTransition` and physics (actions, rendering, texture
  loading, scene presentation) in `SpriteKitPrivate` and the engine.
- The undocumented exports named above.
- Lazy textures and a resource locator in the engine.
- Perry's provider still carries its own engine; moving it onto
  `SpriteKitPrivate` and swift-sprite is a separate Perry change.

The API is based on the public SDK declarations. Behavior comes from the
public documentation, the engine's own measured tests and the original Perry
provider.
