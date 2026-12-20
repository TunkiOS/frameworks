# SpriteKit

The Swift overlay of the `SpriteKit` module: `SKColor` (`NSColor` on macOS,
`UIColor` on iOS), warp geometry grids built from arrays of positions
(`SKWarpGeometryGrid.init(columns:rows:sourcePositions:destinationPositions:)`
and the `replacingBy...Positions` methods), and the deprecated playground
quick looks of `SKShapeNode`, `SKSpriteNode`, `SKTexture` and
`SKTextureAtlas`. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own.

It is compiled as the module `SpriteKit` over the SDK's Objective-C
headers, with library evolution:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh SpriteKit <output directory>

which writes `libswiftSpriteKit.dylib`, installed as
`/usr/lib/swift/libswiftSpriteKit.dylib`. It builds for macOS (x86_64 and
arm64) and for iOS (device and simulator).

How it works:

- A warp grid initializer passes the position arrays to the framework's
  own initializer; an empty array leaves that set of positions at its
  default, and a non-empty one must have a position for each of the
  `(columns + 1) * (rows + 1)` vertices.
- The quick looks are a choice of content: a texture is its image, a
  sprite its texture (or its color when it has none), a shape node itself
  as a sprite, an atlas its first texture by name.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftSpriteKit.tbd`. What it still lacks:

- the initializing entry point (`fc`) of the convenience initializer
  `SKWarpGeometryGrid.init(columns:rows:sourcePositions:destinationPositions:)`,
  which Swift does not emit for convenience initializers; the allocating
  one programs call is there.
