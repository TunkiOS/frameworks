# GameplayKit

The Swift overlay of GameplayKit: paths and polygon obstacles built from
arrays of points, and the generic component and state lookups of `GKEntity`
and `GKStateMachine`. Its declarations are the module's public API and
binary interface, which programs built against the SDK link to; the code
behind them is this project's own, written from the public documentation.
It covers what the Swift 5.0 overlay Xcode ships as a file has.

It is compiled as the module `GameplayKit` over the SDK's Objective-C
headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh GameplayKit <output directory>

which writes `libswiftGameplayKit.dylib`, installed as
`/usr/lib/swift/libswiftGameplayKit.dylib`.

How it works:

- The array initializers pass the points and their count to the
  Objective-C initializers the headers rename for Swift.
- `-[GKStateMachine stateForClass:]`, which the header keeps out of Swift,
  is sent through an Objective-C protocol of that one method.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftGameplayKit.tbd`. What it still lacks:

- the initializing entry points (`fc`) of the convenience initializers
  `GKPath.init(points:radius:cyclical:)` (both) and
  `GKPolygonObstacle.init(points:)`, which Swift doesn't emit for
  convenience initializers and which only a subclass's initializer would
  call; the allocating ones programs call are there.
