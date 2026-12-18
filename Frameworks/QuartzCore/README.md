# QuartzCore

Core Animation as a framework of its own, built like UIKit and AppKit: the
Objective-C interface is the headers in `Headers/`, written for this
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
  `geometryFlipped`), appearance and contents properties, the layer tree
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

## Notes

- The name constants (`kCAFillModeForwards`, `kCAMediaTimingFunctionEaseIn`,
  `kCAAnimationDiscrete`, `kCATransitionPush`, `kCAValueFunctionRotateZ`, and
  the rest) are `static` in the headers, with the same strings as the SDK's.
  Source that includes these headers sees them, and so do Swift programs
  (`.forwards`, `.easeIn`, ...). A program already built against the SDK
  looks them up as exported symbols, which this framework does not export
  yet: the implemented-framework build compiles Swift only, and Swift cannot
  define an Objective-C string global.
- `CAMediaTimingFunction.functionWithName:` raises
  `CAMediaTimingFunctionInvalid` for an unknown name.
- Values read from the system's QuartzCore through its public API (the
  defaults, the control points of the named curves, springs' settling
  times) are recorded in the tests and in the `QUIRK:` note in
  `SpringSolver.swift`.

## Missing

Everything else. In particular:

- The layer's animation methods (`addAnimation:forKey:`, `animationForKey:`,
  `removeAnimationForKey:`, `removeAllAnimations`, `animationKeys`), and
  `CALayer`'s conformance to `CAMediaTiming` (its timing properties are
  declared on the class itself, without `fillMode`).
- Compositing and rendering: nothing is drawn to a screen, `renderInContext:`
  is absent, and `shouldRasterize`, `filters`, `mask`, shadows and the like
  are kept but have no effect (hit testing ignores a layer's mask, and the
  conversions use only the planar part of a transform, not its depth).
- No commit step runs layout or display: `layoutIfNeeded` and
  `displayIfNeeded` are called by the program.
- The exported constants: `CATransform3DIdentity`, the `kCAGravity…`,
  `kCAFilter…`, `kCAContentsFormat…`, `kCACornerCurve…` names and the other
  `NSString` constants. The typed-enum types exist, with no members; build
  values with `init(rawValue:)`. Exported data symbols cannot be written in
  Swift.
- `NSValue` boxing of `CATransform3D` (the Swift overlay in `QuartzCore/` has
  its bridging), `NSSecureCoding`, `CAConstraint`, `constraints`,
  `hasBeenCommitted`, `contentsAreFlipped`, the `onOrderIn` and `onOrderOut`
  actions, and the layer subclasses not listed above (`CAMetalLayer`,
  `CAEAGLLayer`, `CAOpenGLLayer`, `CABackdropLayer`, `CATransformLayer`'s
  hit-testing and flattening rules).
- In the subclasses: the named constants (`kCALineCapRound`,
  `kCAGradientLayerRadial`, `kCAScrollVertically`, `kCAAlignmentCenter`,
  `kCAEmitterLayerCircle` and the rest), `CAEmitterCell`'s `CAMediaTiming`
  and secure-coding conformances, and everything that would use the state:
  drawing a path, text or gradient, tiling, producing the replicated
  instances, running particles. `CATextLayer`'s default font is made
  through CoreText.
- In `CATransaction`: the timing function setting, the `kCATransaction…`
  key constants, and waiting for animations before the completion block runs.
- The animation classes' `CAAction` and `NSSecureCoding` conformances;
  `preferredFrameRateRange`; `CATransition.filter`.
- Applying `rotationMode` along a path (it is stored and copied only).
- The settling time of a spring that is allowed to be overdamped: the
  system's figures were observed to follow a different rule (see
  `SpringSolver.swift`), so this framework's are later than the system's.
- Telling the delegate that an animation started or stopped: that belongs to
  whatever runs the animation.
