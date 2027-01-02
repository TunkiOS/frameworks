# QuartzCore

Core Animation as a framework of its own, built like UIKit and AppKit: the
Objective-C interface is the headers in `include/<Name>/`, written for this
project from public documentation and the SDK's declarations, and the
classes behind them are Swift with `@objc @implementation`. (The Swift
overlay that bridges `CATransform3D` and `CAFrameRateRange` is a separate
directory, `QuartzCore/`.)

    Scripts/build-implemented-framework.sh QuartzCore <output directory>
    Scripts/test-implemented-framework.sh QuartzCore

## Present

- `CATransaction`: nesting `begin` and `commit`, the implicit transaction
  that ends with the run loop's turn, `disableActions`, `animationDuration`,
  stored values and the completion block.
- `CATransform3D` and its functions (`CATransform3DMakeTranslation`,
  `…Scale`, `…Rotation`, `Translate`, `Scale`, `Rotate`, `Concat`, `Invert`,
  the affine conversions, `IsIdentity`, `IsAffine`, `EqualToTransform`).
- `CALayer`, as state: geometry (`bounds`, `position`, `zPosition`,
  `anchorPoint`, `transform`, `frame`, `sublayerTransform`,
  `geometryFlipped`, and `flipsHorizontalAxis`, which no header declares and
  UIKit's collection view sets to count from its right edge), appearance and
  contents properties, the layer tree
  (`addSublayer:`, the `insertSublayer:` forms, `replaceSublayer:with:`,
  `removeFromSuperlayer`, `sublayers`, `mask`), point, rectangle and time
  conversion (`nil` is the space above the topmost layer, whose own
  transform counts), `hitTest:` and `containsPoint:` (by `zPosition`, then
  order; hidden and fully transparent layers are skipped), the timing
  properties and `convertTime:`, layout (`setNeedsLayout`, `layoutIfNeeded`,
  `layoutSublayers`, `CALayoutManager`) and display (`setNeedsDisplay`,
  `display`, `drawInContext:`, which makes an image for the contents when
  the delegate or a subclass draws).
- Actions: a change of a property asks `actionForKey:` before the value
  changes (the delegate, then `actions`, then `style`'s `actions`, then
  `+defaultActionForKey:`; `NSNull` stops the search) and runs what it found
  after, unless the transaction has `disableActions`. Setting an equal value
  asks nothing. `CAAction`, `CALayerDelegate` (including
  `layerWillDraw:`), and `NSNull` as an action that does nothing.
- Key-value coding: `valueForKey:` and `setValue:forKey:` reach the
  properties; other keys are stored and read back, and key paths into points,
  sizes and rectangles (`position.x`, `bounds.size.width`) work.
- The layer subclasses, as state: `CAShapeLayer`, `CATextLayer`,
  `CAGradientLayer`, `CAScrollLayer` (`scrollToPoint:`, `scrollToRect:`, the
  scroll mode, and `CALayer`'s `scrollPoint:`, `scrollRectToVisible:` and
  `visibleRect`), `CATiledLayer`, `CAReplicatorLayer`, `CATransformLayer`,
  `CAEmitterLayer` and `CAEmitterCell`. Each keeps its properties with the
  system's defaults, asks for actions like `CALayer` does, and is copied
  with its values into a presentation layer. They draw, tile, replicate
  and emit nothing. The name-valued properties have typed-string types
  (`CAShapeLayerLineCap` and the like); build values with
  `init(rawValue:)` from the spellings in the headers.
- `presentationLayer` (a copy made through `initWithLayer:`, which the layer
  itself leaves empty so a subclass copies its own properties) and
  `modelLayer`.

Provenance of the behavior beyond the documentation: the order of
delegate calls, what conversion to `nil` means, the hit-test rules, the
defaults and the key paths were read off the system's layers through the
public API, and `Tests/LayerTests.swift` pins them.

- The animation classes, with no layer needed to run them: `CAMediaTiming`
  (the protocol and the fill mode names), `CAMediaTimingFunction` (the
  named curves and cubic Bezier evaluation), `CAAnimation` with its
  delegate protocol, `CAPropertyAnimation`, `CABasicAnimation`,
  `CAKeyframeAnimation`, `CAAnimationGroup`, `CATransition`,
  `CASpringAnimation` and `CAValueFunction`. Copying works, and so do the
  documented defaults.
- The animation maths, readable at any chosen time through methods whose
  names start with `_compat` (`-_compatProgressAtTime:`,
  `-_compatValueAtTime:modelValue:`, `-_compatValuesAtTime:modelValues:`,
  `-_compatEndTime`, `-[CAMediaTimingFunction _compatValueAtProgress:]`,
  `-[CASpringAnimation _compatProgressAtElapsedTime:]`): begin time, speed,
  time offset, repeat count and duration, reversal, fill modes, timing
  curves, springs (settling time included), from, to and by values, additive
  and cumulative animations, keyframes in all five calculation modes with
  key times and per-stretch timing functions, animation along a path, value
  functions, groups, and mixing of numbers, lists of numbers, boxed
  structs (points, sizes, rects, transforms, which mix by scale, rotation
  and translation) and colors. A layer picks these up to draw the
  presentation; none of it touches a layer.

- Animations on layers: `addAnimation:forKey:` runs a copy (one under the
  same key is replaced; with no key it runs but is not listed),
  `animationForKey:`, `removeAnimationForKey:`, `removeAllAnimations` and
  `animationKeys`. An animation with a zero begin time starts at the layer's
  current time. `CALayer` adopts `CAMediaTiming`, including `fillMode`.
  `presentationLayer` shows the animations' values at the present time
  (`-_compatPresentationLayerAtTime:` at a chosen time of the layer's own),
  applied to a copy without asking for actions; the model layer keeps its
  values. When several animations change one key path the one added last
  shows. `-_compatRemoveFinishedAnimationsAtTime:` stops the ended ones
  that are set to be removed on completion.
- Key paths into the transform: `transform.rotation.z` (and `.x`, `.y`, and
  a bare `transform.rotation`), `transform.scale` and its `.x`, `.y`, `.z`,
  and `transform.translation.x`, `.y`, `.z`, to read and to set. Setting
  one keeps the rest of the matrix; `CABasicAnimation` can use them.
- `CACurrentMediaTime()`, the uptime clock that begin times are on.
- The animations' lifecycle: a clock on the main queue tells an animation's
  delegate `animationDidStart:` once its begin time has passed and
  `animationDidStop:finished:` at its end (finished), then removes the animation if
  it is set to be removed on completion. Removing or replacing one that is
  running tells its delegate it did not finish; one that never began says
  nothing (both as the system's layers behave). Nothing is called during
  `addAnimation:forKey:`; `+[CATransaction flush]` handles what is due.
  `CAAnimation` is a `CAAction`: run for a key, it is added to the layer
  under that key. `-_compatRunAnimationEventsAtTime:` does the same at a
  chosen time.
- A transaction's completion block waits for the animations added while it
  was open: it runs, on the main queue, after the last has finished or been
  removed (at once if there were none). Animations of an inner transaction
  hold only that one.
- `CADisplayLink`: calls its target once a frame (60 a second, or slower by
  `preferredFramesPerSecond`, `frameInterval` or `preferredFrameRateRange`)
  on the run loop and mode it is added to; paused links make no calls.
- `CAMetalLayer` drawables: with a device and a size, `nextDrawable` hands out
  textures of the layer's device, up to `maximumDrawableCount` at once. Asking
  for one beyond that waits a second (or for ever with timeouts off). A
  presented drawable comes free a display interval after the one presented
  before it (at once with `displaySyncEnabled` off), and its texture is
  reused; one let go comes back at once. `CAMetalDisplayLink` gives its
  delegate the next drawable each frame, with when the frame is due and shown.
- `CAPresentationModifier` and `CAPresentationModifierGroup` (private in the
  system): a modifier on a layer shows its value in the presentation layer in
  place of the layer's or added to it; in a group the values show when the
  group is flushed. The model keeps its own values.
- `+[CATransaction addCommitHandler:forPhase:]` and `CATransactionCompletionItem` (private in the system): blocks that are
  called when the outermost transaction is committed, and holds on a completion block. Handlers added outside a
  transaction are called at the next flush, or on the main queue's next turn.
- `CAContext`, `CALayerHost` and `CAPackage` (private in the system): contexts
  are found by id in the process, hosts keep their context id and settings,
  and a package loads with an empty root layer (the archive formats are not
  read). The `CAImageQueue` functions take buffers of pixels and show the
  latest picture inserted.
- `CAStateController`, `CAState` and its elements, and the states of a `CALayer` (private in the system): named sets of
  changes that are made to layers and taken back. Transitions between states aren't animated, animations can't be added
  by a state, and states aren't archived.
- `LayerCompositor`: draws a layer tree into BGRA frames, once a tick (the
  caller's, or a `CADisplayLink` through `start`), when a frame was asked for
  or any layer has an animation, and hands each frame to a
  `LayerCompositorSink`. A platform layer adapter shows the frames with the
  display extension's `present`.

## QuartzCorePrivate

The logic that does not depend on Objective-C types lives in the sibling
`QuartzCorePrivate` framework (`Frameworks/QuartzCore/Private`, a Swift module of the root `Package.swift` and also a Swift
framework): timing, Bézier and spring solvers, keyframes, the animation
evaluator, value functions, key paths into structures and transforms, the
transaction stack, the animation clock, and the stored values of the
shape, gradient, text, tiled, scroll, replicator and emitter layers and
cells. Its API is public and documented, so other Swift code can use it
without the Objective-C classes. `Dependencies` makes the build script build it first.

Still in QuartzCore: `LayerState`, the stored values of `CALayer`, whose
fields are typed by the Objective-C headers (enums, option sets,
`CATransform3D`, `CAAnimation`).

## Notes

- The name constants (`kCAFillModeForwards`, `kCAMediaTimingFunctionEaseIn`,
  `kCAAnimationDiscrete`, `kCATransitionPush`, `kCAValueFunctionRotateZ`, and
  the rest) are `static` in the headers, with the same strings as the SDK's.
  Source that includes these headers sees them, and so do Swift programs
  (`.forwards`, `.easeIn`, ...). A program already built against the SDK
  looks them up as exported symbols, which `Sources/Constants.m` defines.
- `CAMediaTimingFunction.functionWithName:` raises
  `CAMediaTimingFunctionInvalid` for an unknown name.
- Values read from the system's QuartzCore through its public API (the
  defaults, the control points of the named curves, springs' settling
  times) are recorded in the tests and in the `QUIRK:` note in
  `SpringSolver.swift`.

## Missing

Everything else. In particular:

- Implicit animations follow the system's rule that a layer must be in a
  tree and committed (`hasBeenCommitted`: a transaction has ended, or
  `CATransaction.flush()` or the main queue's next turn has come, since it
  joined). Its own standalone layers, read through the public API, ask no
  action for any key and start none. Then `action(forKey:)`, when nothing
  else answers, gives an animation from the value shown to the new one,
  lasting `CATransaction.animationDuration`, for the geometry, color, opacity,
  border and shadow keys and the shape, gradient, text and replicator keys
  that are numbers or colors. A change from no color (nil) starts none.
  The transaction's timing function is not applied. The first commit is
  noted for a layer when it joins a tree, not when a render server would
  take it, so it can differ in timing from the system's.
- `transform.rotation.x` and `.y` read and set a rotation by the simple
  rule (the angle of one row of the matrix), which is right for a single
  rotation and not for a matrix that combines turns about several axes.
- Compositing and rendering: nothing is drawn to a screen. `renderInContext:`
  draws the layer and its sublayers into a context: backgrounds, borders,
  rounded corners, images (by contents rectangle, contents center and
  gravity; upside down for a macOS program, upright for an iOS or Mac Catalyst
  one, as the system's), what a
  delegate or subclass draws, sublayer transforms, opacity, masks and
  shadows. A shadow is cast by what is drawn (`shadowPath` is not used), and
  its offset and blur follow the layers' transforms but not the context's, as
  the system's `renderInContext:` was observed to do. Corners, filters and
  backdrops are drawn as well (see "Corners, filters and backdrops"), and shape
  layers fill and stroke their path (the stroke cut to start and end by length) and
  gradient layers draw axial, radial and conic gradients (the conic one turns
  clockwise from the direction of the end point, a choice made without a
  reference to check it against); text layers set their string from the top of
  the bounds (wrapping, alignment and truncation by the paragraph style);
  replicators draw their sublayers once per instance (without the color
  offsets); emitters draw the particles of a seeded simulation at the time
  since the layer was made (cell images tinted by the cell color, with its color offsets and
  speeds; the cells a cell makes are born along its life); tiled layers draw as one piece through
  their delegate. `shouldRasterize` and `backgroundFilters` are kept
  but have no effect (hit testing ignores a layer's mask, and the
  conversions use only the planar part of a transform, not its depth). A
  sublayer whose transform reaches into depth (perspective, a turn about x or y)
  is drawn flat into an image and laid on its projected rectangle in 16 by 16
  pieces; the order of sublayers is still by `zPosition` alone, so layers that
  pass through one another are not intersected, and a `sublayerTransform` is
  applied in the plane only.
- No commit step runs layout or display: `layoutIfNeeded` and
  `displayIfNeeded` are called by the program.
- The constants are exported data symbols, defined in `Sources/Constants.m`
  (the build script compiles C and Objective-C sources beside the Swift).
  `Sources/PrivateNames.m` has 74 exports that no header declares and
  SwiftUICore binds: the names of filters, blend modes and their inputs, a few
  of layers' contents, and `CALayerGetSuperlayer`. A filter's name being here
  doesn't mean that a layer draws the filter.
- `NSValue` boxing of `CATransform3D` (the Swift overlay in `QuartzCore/` has
  its bridging). `CAEAGLLayer` keeps its settings and has no GPU behind it.
  A `CAMetalLayer` draws the texture of the drawable presented last (8-bit
  BGRA or RGBA, not private storage), read when the layer is drawn, not when
  the command buffer finishes. `CAOpenGLLayer` (macOS only,
  behind `TARGET_OS_OSX`) keeps its settings and draws nothing: there is no
  OpenGL context. Absent are `CATransformLayer`'s hit-testing and flattening
  rules. `preferredFrameRateRange` is kept and nothing uses it.
- In the subclasses: `CAEmitterCell`'s `CAMediaTiming` conformance.
- In `CATransaction`: the timing function setting.
- Applying `rotationMode` along a path (it is stored and copied only).
- The settling time of a spring that is allowed to be overdamped: the
  system's figures were observed to follow a different rule (see
  `SpringSolver.swift`), so this framework's are later than the system's.

## Corners, filters and backdrops

What the screen shows and the system's `renderInContext:` leaves out in part,
so it was observed with `CARenderer` on macOS 27.0; `CornerCurveTests` and
`BackdropTests` hold the levels it gave.

- Corners are circular or continuous (`CornerOutline` in QuartzCorePrivate), on
  the masked corners, or with a radius for each (`cornerRadii`, private in the
  system). The background, the border, the shadow, clipping and backdrops
  follow one outline. A continuous corner with little room turns into an arc.
  A radius is at most half the shorter side.
- A `CABackdropLayer` shows what is behind it through its filters: the tree is
  drawn again up to the layer, with the context's own pixels under it when it is
  a bitmap (`CABackdropScene.swift`). The layer's background color goes through
  the filters, its sublayers lie over them, and corners, mask and opacity apply.
  The passes of one drawing take what the layers show from one moment
  (`CALayerMoment`), so that running animations do not move them in between.
  The copies a replicator makes of a backdrop all show the first one's picture,
  and only as much of it as can be seen of the first.
- `CAFilter`: `gaussianBlur` (with `inputNormalizeEdges`), `colorSaturate`,
  `colorBrightness`, `colorContrast`, `colorHueRotate`, `colorInvert`,
  `colorMatrix`, and the vibrant ones, `vibrantColorMatrix`, `vibrantLight` and
  `vibrantDark`, on any layer. Other kinds, `variableBlur` among them, and Core
  Image filters are kept and draw nothing.
- `compositingFilter` lays a layer over others by the blend modes' names, as a
  string, a `CAFilter` or a Core Image filter of that name.
- Not done: a backdrop's `scale`, which makes the system's blur a little
  softer, and `groupName`; backdrops in a mask or in a layer turned out of the
  plane show no picture. A program that draws layers by itself, as UIKit does,
  uses `CABackdropScene.h` and the category `CompatDrawing` of `CALayer`.

## Archiving

Layers, animations, timing and value functions and constraints adopt
`NSSecureCoding`. A layer archives its own values (geometry, colors,
transforms, the typed names, timing), its sublayers and its mask, and the
values of its subclass that are numbers, strings, points, sizes, colors or
lists of them. It leaves out contents, paths, fonts, filters, the delegate,
actions, a shape's path and a text layer's string. An
animation archives its settings that differ from the defaults and those of
its class, leaving out the delegate and values that cannot be archived (a
color, a path). An emitter cell archives the values that were set, its color and the cells it makes, not its image.

## Shared portable implementation and SDK coverage

`QuartzCorePrivate` is a directly consumable Swift package product. On Linux
it builds the portable timing, spring, display-link clock and dynamic-range
preferences from the same sources as the native framework. The existing layer
state and Core Graphics integration continue to build on Darwin.

The current SDK audit adds the `CAFrameRateRangeMake` C export and the missing
contents-format, dynamic-range and tone-mapping constants, plus their CALayer
properties. The display settings are stored and copied to presentation layers.

The SDK scan of the documented declarations and exported symbols finds nothing
missing and nothing differing on macOS, iOS, the iOS simulator and Mac Catalyst
(arm64 and x86_64 where they exist). The private instance variables the headers
declare are declared here too, so a subclass compiled against the SDK sees the
same layout; `CAValueFunction`'s two protected ones are also exported as offset
symbols from `Constants.m`, matching its first two stored properties. The Swift
view of `CAFrameRateRange` (a preferred rate that reads as `nil` when unset, and
`==`) is part of the framework as well as the overlay.

The renderer classes, EDR metadata, remote-layer classes and renderer options
are now exported. The SDK-compiled renderer ABI test checks Objective-C factory
dispatch, immutable metadata copy and secure archive, frame update regions,
and local remote-client registration. The renderer draws into CPU-accessible BGRA
Metal textures; cross-process Mach layer transport and EDR display processing
require platform implementations.

The SDK audit finds all 615 documented declarations and 191 documented exports
on macOS, all 560 declarations and 183 exports on iOS, and all 618 declarations
and 191 exports on Mac Catalyst. The residency-set getter is declared nullable
because it returns nil when a Metal device cannot create a residency set; the
SDK declares it nonnull. The portable layer autoresizing and renderer frame
state tests cover implementations shared with Perry.
