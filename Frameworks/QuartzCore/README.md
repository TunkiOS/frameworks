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

## Missing

Everything else, `CALayer` and the animation classes first. In
`CATransaction`: the timing function setting, the `kCATransaction…` key
constants, and waiting for animations before the completion block runs (no
animation exists yet).
