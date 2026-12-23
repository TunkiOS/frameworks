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
- `ActionModel`, `ActionTimingCode` and `SoundFileLength`: an `SKAction`'s engine
  action with the duration, speed and timing mode set on it since it was made, the
  SDK's timing codes, and the length of a WAVE file that
  `playSoundFileNamed(_:waitForCompletion:)` waits for. A duration set later reads
  back whatever the speed (and as given when negative) and retimes a single action,
  but only reads back on a sequence, group or repeat, as observed on macOS 27.
  `copy()` makes a new action.
- `KeyframeList`: an `SKKeyframeSequence`'s keyframes and modes, with the edits,
  sampling and the engine sequences emitters take. Sequences archive under the
  system's keys (`_values`, `_times`, `_interpolationMode`, `_repeatMode`), and
  arrays of different lengths raise `NSInvalidArgumentException`, as observed.
- `LabelStyle`, `TextTruncation`, `GlyphSheet` and `GlyphSheetCache`: a label's
  alignment, blend and tint settings, which characters a truncating paragraph keeps,
  and the layout and caching of the glyph sheets labels draw from. Core Text measures
  and draws the glyphs in the framework.
- `ShapeGeometry`, `WarpGridLayout`, `EmitterSettings`, `SpriteCenterRect` and
  `BlendModeCode`: the geometry and code mappings of shape nodes, warp grids,
  emitters, sprites and blend modes.

## Content, tiles and media

Texture atlases, mutable and generated textures, tile sets and maps, video and
audio nodes, reference nodes, `.sks` loading and `SKRenderer` run on swift-sprite:

- `TileNeighborhood` and `TilePlacement` find a cell's neighbours for each tile
  layout (grid, isometric, flat and pointy hexagons) and choose among a rule's
  definitions by weight; `AtlasBuilder` packs named images onto one sheet;
  `NoiseTexture` makes noise textures; `SceneFileReader` reads `.sks` files.
- `SKTileMapNode` keeps its cells and reconfigures the engine's `TileMap` in place when a new
  tile definition appears. Maps loaded from a `.sks` file keep the tile set they
  carry: `tileSet` has its groups, rules and definitions (names, adjacency,
  placement weights, user data, normal maps, default group and tile size), and
  `tileGroup(atColumn:row:)` and `tileDefinition(atColumn:row:)` give each cell's
  objects; the archived `enableAutomapping` is restored. A definition shared by
  groups stays one object.
- `SKTileSet(named:)` reads every `.sks` file in the main bundle and takes the first
  whose root is a tile set of that name (the file's name does not matter);
  `SKTileSet(from:)` reads a file whose root is a tile set. Files holding an array
  of sets are not read, as observed with the system on macOS 27; a scene that names
  its tile set still falls back to them. A set made from groups suggests its first
  definition's size as `defaultTileSize`.
- Named lookups (`SKTexture(imageNamed:)`, `SKTextureAtlas(named:)`, tile sets) find
  resources as observed with the system on macOS 27, through the engine's
  `ResourceLocator`: with or without an extension (png, jpg, tiff and the other
  image types), a path below the resource folder but no search of subfolders,
  letter case as written, and the display scale's `@2x`/`@3x` variant first. An
  image's size in points is its pixels divided by the scale its name declares.
  Images inside compiled atlases are found by name too; asset catalog images are
  read through `NSImage`/`UIImage` when the bundle has an `Assets.car`; a name that
  finds nothing gives the 128-point placeholder image, and `SKTexture()` has a zero size.
- Textures made from a name read their file only when first needed (drawn,
  measured, preloaded, or turned into an image), through the engine's `LazyImage`;
  every texture of one file shares the image the first one read.
- `SKTextureAtlas(named:)` reads compiled `.atlasc` folders only (a loose `.atlas`
  folder is not found, as with the system), keeps a found atlas for its name, and
  lists `textureNames` as the atlas does, with extensions and scale suffixes.
  `textureNamed(_:)` takes a listed name as it is, or a name without extension or
  scale suffix, choosing the display scale's variant. Its textures are parts of the
  atlas's sheets (rotated or trimmed images are cut out). Preloading reads the
  images; a name that finds no atlas gives an empty one and no error.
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
  `Scene`; a loaded `SKScene` copies the world's gravity and speed and takes its joints, as
  `SKPhysicsJoint` objects of the matching class that the bodies' `joints` list.
- `swift-sprite`'s `SpriteScene` and `SpriteFormats` products are linked into
  `SpriteKitPrivate`; the build script copies the C module maps (`CSystemZlib`)
  that `SpriteFormats` needs beside the Swift modules.

## Dependencies

`Package.swift` builds on swift-sprite's `master`, which has the engine pieces
this needs (node `retainedOwner`, which keeps wrappers alive while a node is in a tree,
`TileMap.reconfigure`, the tree hook, `ScenePresenter`, `Transition`, hit
routing, the archived tile set details and `SpriteKitTileMap`, `ResourceLocator`,
`LazyImage` and `ImageCache`).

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
- `SpriteKit.framework` builds against the SDK's AppKit or UIKit
  (`UsesSDKFrameworks`). Build the Swift package with
  `swift build --target SpriteKit` from a clean `.build/out/Products`: modules
  left there by other frameworks shadow the SDK's.

## Physics, fields and constraints

`SKPhysicsBody`, `SKPhysicsWorld`, `SKPhysicsContact`, the joints, `SKFieldNode`,
`SKRegion`, `SKRange`, `SKConstraint` and `SKReachConstraints` are backed by the
engine's `SpritePhysics` and `SpriteGraph` types. Units were measured through the
public API (150 points to the meter; see `PhysicsUnits`). Known gaps:

- `SKFieldNode.velocityField(with:)` and the `texture` property work as observed in the
  system: a texture's red and green bytes give `(byte - 127) / 127` meters a second, read
  from the middle texel whatever the body's position, times the strength squared (so a
  negative strength does not reverse it) and times the absolute product of the node's x and
  y scales in the scene; the node's turn changes nothing. A vector velocity field ignores its
  node's turn and scale. Other field kinds ignore a texture, as the system's do. The property
  reads nil, and setting nil gives the field its `direction` again. Not matched: how the
  system's texture reading flickers between frames (some runs read zero).
- `SKPhysicsJoint.reactionForce` and `reactionTorque` are the system's: the force and
  torque of the last step in newtons and newton-meters over 120 steps a second (see
  `PhysicsUnits.reactionForce(fromEngine:)`). Measured with pin, fixed and limit joints
  holding a body at rest, where they match to 1e-6; moving, spring and sliding joints
  use the same conversion but were not compared.
- `SKPhysicsBody` and `SKRange` archive as the system does (`PhysicsShapeArchive`): a body is
  written as a `PKPhysicsBody` under PhysicsKit's keys, its mass coming back from its density,
  and that class name is read back as `SKPhysicsBody`. A body of several files its parts
  without keys, as the system's are; a secure archive cannot give back a polygon part's path
  that way, so it keeps the parts before the first polygon (the system's own reading loses
  parts too). Edge chains and loops inside a body of several are written by kind only and are
  not read back. Paths are written as the engine holds them, so a curve's points differ from
  the system's.
- `SKPhysicsBody(polygonFrom:)`, `edgeChainFrom:` and `edgeLoopFrom:` take the path's first
  subpath, and `SKPhysicsBody(bodies:)` takes the first body's density, friction and
  restitution, as observed.

## Archives

Nodes, actions, constraints, regions, joints, the physics world, textures, atlases, tile sets,
shaders, uniforms and scenes write the class names, keys and values the system writes, so each
framework reads the other's archives. `SK*Archive.swift` holds the code, and
`Tests/ArchiveTests.swift` the checks, which also pass on the system's framework. Differences:

- A joint reads back as an `SKPhysicsJoint`; the system's reads back as a PhysicsKit class.
- `SKPhysicsJointLimit`, a part of a texture made from data, a region of a path and a uniform
  of four floats keep their values here; the system loses them.
- A node from an archive runs its actions from the start. Actions made
  of a block, and `reachTo`, keep their duration alone.
- `SKAction(named:)` finds the actions of an `.sks` file: the dictionary under `actions` in its
  root. A name is looked for in the files already read, then in the main bundle.

## Not done

- Rendering, texture loading and scene presentation logic still in the framework
  rather than `SpriteKitPrivate`. Converting Core Graphics paths and colors, and
  measuring and drawing glyphs, need Core Graphics and Core Text and stay there.
- `SKAction.timingFunction` is kept but not applied; the system's starts as nil,
  ours as the identity. `playSoundFileNamed(_:waitForCompletion:)` waits for the
  sound's length but plays nothing. `SKNode.action(forKey:)` returns an action
  whose speed includes any retiming of the one that was run.
- The undocumented exports named above.
- A scene whose tile set cannot be found fails to load, where the system loads the map
  with an empty tile set.
- Perry's provider still carries its own engine; moving it onto
  `SpriteKitPrivate` and swift-sprite is a separate Perry change.

The API is based on the public SDK declarations. Behavior comes from the
public documentation, the engine's own measured tests and the original Perry
provider.
