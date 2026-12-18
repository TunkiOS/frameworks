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

- `CALayer` and everything built on it (another change).
- In `CATransaction`: the timing function setting, the `kCATransaction…` key
  constants, and waiting for animations before the completion block runs.
- The animation classes' `CAAction` and `NSSecureCoding` conformances;
  `preferredFrameRateRange`; `CATransition.filter`.
- Applying `rotationMode` along a path (it is stored and copied only), and
  the string constants as exported symbols (see Notes).
- The settling time of a spring that is allowed to be overdamped: the
  system's figures were observed to follow a different rule (see
  `SpringSolver.swift`), so this framework's are later than the system's.
- Telling the delegate that an animation started or stopped: that belongs to
  whatever runs the animation.
