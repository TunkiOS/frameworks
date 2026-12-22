# SpriteKit

Status: the native interface is complete for the documented Objective-C API.
All 43 SDK headers are declared in `include/SpriteKit` and implemented with
Swift `@objc @implementation` classes over `SpriteKitPrivate` (plus
`Sources/Constants.m` for what Swift cannot express, below). The classes run
on swift-sprite: nodes, scenes, actions, textures and atlases, sprites, labels,
shapes, emitters, tile maps, physics, fields, constraints, transitions and scene
files all have behavior, and `SKView` draws through a CPU renderer. What is not
done is listed under each section below (3D nodes, parts of custom shaders, and
the engine gaps noted there).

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

## Content, tiles and media

Texture atlases, mutable and generated textures, tile sets and maps, video and
audio nodes, reference nodes, `.sks` loading and `SKRenderer` run on swift-sprite:

- `TileNeighborhood` and `TilePlacement` find a cell's neighbours for each tile
  layout (grid, isometric, flat and pointy hexagons) and choose among a rule's
  definitions by weight; `AtlasBuilder` packs named images onto one sheet;
  `NoiseTexture` makes noise textures; `SceneFileReader` reads `.sks` files.
- `SKTileMapNode` keeps its cells and reconfigures the engine's `TileMap` in place when a new
  tile definition appears. Maps loaded from a `.sks` file draw their cells, but
  the groups and definitions behind them are not exposed by the engine's reader,
  so `tileGroup(atColumn:row:)` is nil for them and `SKTileSet(named:)` restores
  only a tile set's name and layout.
- `SKVideoNode` and `SKAudioNode` use the engine's nodes; `SKHostedScene` gives
  its scene an AVPlayer output for video and plays audio through `SKScene.audioEngine`
  (`SKAudioEngineOutput`), as observed in the system: the engine has an
  `AVAudioEnvironmentNode` feeding its main mixer; a node's `avAudioNode` (an
  `AVAudioPlayerNode` for a sound file, made with the node, or the node the app gave)
  is attached and connected to the environment while the node is in the scene and
  detached when it leaves; the engine starts when the scene is presented and stops when
  it leaves its view. Volume, pan and rate actions set the engine node's mixing volume,
  pan and rate (rate held to 0.5...2), a positional node's scene position its mixing
  position, and the scene's listener the environment's listener position. An app's
  `AVAudioPlayerNode` is played, paused and stopped with the audio node; other node kinds
  are only connected. Audio nodes are positional by default. Not matched: what
  `isPositional = false` changes in the system (its player keeps its last position).
- `SKRenderer` draws with the CPU renderer and puts the picture on the target
  with a small Metal pipeline, so it needs a Metal device. Its debug overlays
  (`showsNodeCount`, `showsDrawCount`, `showsQuadCount`, `showsPhysics`,
  `showsFields`) and the same on `SKView` (plus `showsFPS`) are drawn by the CPU
  renderer over the finished picture: the counters are white text at the
  bottom-right on one line (`nodes:3 draws:1 quads:1`, laid out from what the
  system's renderer draws), physics bodies are outlined and field regions
  drawn with spokes from the field's position, both in the system's teal. The
  counts are the scene's node count (the scene included), the frame's draw
  batches and its quads. `SKView.showsFPS` adds a smoothed `NN fps` in front of
  the counters once a second frame has been drawn; where the system puts it was
  not observed. The field overlay is a simplified picture, not the system's
  rays. `SKRenderer` has no `showsFPS`, as in the SDK.
- `SKTexture.filteringMode` is honored by the CPU renderer: nearest picks the
  texel under each pixel, linear (the default) blends the four around it with the
  edges clamped. A setting applies to every texture cut from the same image, such
  as the cells of an atlas sheet, and to sprites already showing it, because
  sampling is chosen by the image. Custom shaders sample linearly whatever the
  mode, as the system's do (observed with `u_texture` and texture uniforms).
  `usesMipmaps` is kept: the system draws a minified texture the same with and
  without it (observed through `SKView.texture(from:)` and `SKRenderer`).
- `SKEffectNode.shouldCenterFilter` is kept and forwarded to the engine. Observed
  against the system with blur, bump, vortex, pinch, zoom blur and vignette filters,
  contents on and off the node's origin and a scaled, rotated node, through
  `SKRenderer` and `texture(from:)`, the picture is identical for both values, so
  the engine draws the same either way.
- `SKShader` sources run on the CPU renderer through a small interpreter of
  GLSL ES 1.00 (`GLSLProgram`, `GLSLMachine`, `CustomShaderCache`), written from
  the Khronos specification. Supported: `void main()` and user functions
  (overloads, prototypes, `in`/`out`/`inout`); `float`, `int`, `bool`, `vec2-4`,
  `ivec2-4`, `bvec2-4`, `mat2-4` and `sampler2D` with constructors, swizzles
  (`xyzw`, `rgba`, `stpq`, also as assignment targets), indexing and the GLSL
  operators (scalar broadcasting, matrix-vector and matrix-matrix products,
  integer-vector arithmetic, `&&` `||` `^^`, `?:`, `++` `--`, compound
  assignment, and the bit operators `&` `|` `^` `~` `<<` `>>` with their compound
  assignments on `int` and `ivecN`, as GLSL ES 3.00 describes them); fixed-size arrays
  of any type, including arrays of arrays as GLSL ES 3.10 describes them (indexing, as
  members, as function parameters and results, as uniforms; sizes are constant
  integers; array types such as `float[3]`, constructors `float[3](...)` and
  `float[](...)`, initializers, `float a[] = ...` sized by its initializer,
  copying on assignment and call); structures (declaration, constructors,
  member access and assignment, nesting, comparison, as function parameters and
  results, as uniforms, initialized globals); initializer lists in braces for
  arrays and structures; `if`/`else`,
  `for`, `while`, `do`, `break`, `continue`, `return`, `discard`; `const`,
  `uniform`, `attribute` and `varying` declarations and precision qualifiers;
  the preprocessor: `#define` of names and of macros with parameters, `#undef`,
  `#if`/`#ifdef`/`#ifndef`/`#elif`/`#else`/`#endif` (with `defined`, integer
  arithmetic, bit operators and comparisons, macros), `#error`, and `#version`, `#extension`,
  `#pragma` and `#line` read and ignored, `__LINE__` and `__VERSION__` (100;
  `GL_ES` is left undefined, so an `#ifdef GL_ES` precision guard is skipped);
  the built-ins `sin cos tan asin acos
  atan radians degrees pow exp log exp2 log2 sqrt inversesqrt abs sign floor
  ceil fract trunc round mod min max clamp mix step smoothstep length distance
  dot cross normalize reflect refract faceforward matrixCompMult transpose
  lessThan lessThanEqual greaterThan greaterThanEqual equal notEqual any all
  not texture2D`, and `SKDefaultShading()`. Inputs: `v_tex_coord`,
  `v_color_mix`, `v_path_distance`, `u_time`, `u_path_length`, `u_sprite_size`,
  `u_texture`, `gl_FragCoord`, `gl_FragColor`, plus every uniform (including
  texture uniforms) and attribute without needing a declaration. Not supported
  (the shader then draws as the standard one): a `precision` statement
  (SpriteKit's own compiler rejects it too) and `uint`. The system's compiler
  accepts the bit operators and arrays of arrays (observed on macOS 27). `GLSLProgram` takes array and
  structure uniforms, but the engine's `ShaderValue` has no array or structure
  cases yet, so `SKUniform` cannot carry them. SpriteKit's own compiler also
  rejects `ivecN`/`bvecN` (observed on macOS 27: unknown type name),
  structure constructors, `#version` and `#extension`; the interpreter accepts them
  as the language specification describes, and takes array constructors,
  initialized arrays and brace lists, which GLSL ES 1.00 leaves out, as later
  versions of the language describe them. Loops and calls share a budget of
  100 000 steps per pixel, then stop with the color written so far; textures
  are sampled linearly with clamped edges; `u_sprite_size` is the size of the box
  around the batch's geometry, so it overstates a rotated sprite. A source that
  fails to parse, or breaks the language's typing while running, draws as
  `SKDefaultShading()` would.
- `SKTransformNode` shows its children as the system does, seen straight on without
  perspective: the engine node's `linearMap` is the rotation matrix's transpose with its
  depth dropped (`RotationMath.projection`), so x and y rotations foreshorten, rotating
  about z alone turns clockwise on screen, and the scale acts after the rotation; the
  matrix, quaternion and Euler angles agree. Frames, hit tests and `convert` follow.
  Limits: nothing is drawn in depth (no z ordering between tilted nodes, no lighting
  change), and physics bodies on a tilted node follow the engine's rotation and scale only.
- `SK3DNode` stays minimal: SceneKit is not imported into this module.
- `SK3DNode` draws its SceneKit scene without linking SceneKit: `Sources/Constants.m` finds `SCNRenderer`
  and its methods at run time (only when a scene was given, so the program already loaded SceneKit), takes
  a snapshot of the viewport each frame into an engine sprite (`SK3DNodeSprite.swift`), advances `sceneTime`
  while `playing` and wraps it at the scene's end time when `loops`, and answers `hitTest:options:`,
  `projectPoint:` and `unprojectPoint:` through the renderer, in the picture's pixels with y up. Without
  SceneKit, a Metal device or a scene the node stays a blank sprite. A scene with no end time does not loop.
- A label's `lineBreakMode` property changes nothing, as in the system; a head, middle or tail truncating
  paragraph style in an attributed text keeps each paragraph to one line of the layout width, with an ellipsis.
- The engine's `.sks` loader joins physics bodies and joints inside the loaded
  `Scene`; a loaded `SKScene` copies the world's gravity and speed, but not its joints.
- `swift-sprite`'s `SpriteScene` and `SpriteFormats` products are linked into
  `SpriteKitPrivate`; the build script copies the C module maps (`CSystemZlib`)
  that `SpriteFormats` needs beside the Swift modules.

## Dependencies

`Package.swift` builds on swift-sprite's `master`, which has the engine pieces
this needs (node `retainedOwner`, which keeps wrappers alive while a node is in a tree,
`TileMap.reconfigure`, the tree hook, `ScenePresenter`, `Transition`, hit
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
- `SKFieldNode.velocityField(with:)` and the `texture` property work as observed in the
  system: a texture's red and green bytes give `(byte - 127) / 127` meters a second, read
  from the middle texel whatever the body's position, times the strength squared (so a
  negative strength does not reverse it); the property reads nil, and setting nil gives the
  field its `direction` again. Not matched: how the system's reading flickers between
  frames, whether a rotated or scaled field node changes the sample, and other field
  kinds given a texture, which ignore it.
- `SKPhysicsJoint.reactionForce` and `reactionTorque` are the system's: the force and
  torque of the last step in newtons and newton-meters over 120 steps a second (see
  `PhysicsUnits.reactionForce(fromEngine:)`). Measured with pin, fixed and limit joints
  holding a body at rest, where they match to 1e-6; moving, spring and sliding joints
  use the same conversion but were not compared.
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
