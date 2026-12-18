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

## Missing

Everything else. In particular:

- The animation classes and the layer's animation methods
  (`addAnimation:forKey:`, `animationForKey:`, `removeAnimationForKey:`,
  `removeAllAnimations`, `animationKeys`); `CAMediaTiming` and
  `CAMediaTimingFunction`. The timing properties `CALayer` has are declared
  on the class itself, without conforming to the protocol or having
  `fillMode`; the conformance is added once the protocol exists.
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
  key constants, and waiting for animations before the completion block
  runs (no animation exists yet).
