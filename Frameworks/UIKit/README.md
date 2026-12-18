# UIKit

UIKit as a framework of its own: the Objective-C interface is the headers in
`Headers/`, written for this project from Apple's public documentation, and
every class behind them is Swift, declared with `@objc @implementation`. A
program built against the SDK sees plain Objective-C classes, so it can
subclass them from Objective-C or Swift, generic Swift subclasses included
(`Tests/ResponderTests.swift` checks that).

Build and test, on a Mac with Xcode:

    Scripts/build-implemented-framework.sh UIKit <output directory>
    Scripts/test-implemented-framework.sh UIKit

`FRAMEWORK_TARGET` picks the target: Mac Catalyst (`arm64-apple-ios18.0-macabi`,
or `x86_64-` for Intel) by default, which Mac Catalyst programs, Darwin
loaders and Tunki OS share; `arm64-apple-macos15.0` and the iOS and
simulator triples work too.

What the library must keep to:

- The framework's headers, not the SDK's, define `UIKit` while it builds, and
  the build puts Catalyst's own frameworks directory (where the SDK's UIKit
  lives) off the search path.
- A stored property of a type whose size can change under library evolution
  (`Date`, say) can't live in an `@implementation`; it goes in a final
  object kept in an `@nonobjc` property.
- Everything is built over the public interfaces of the frameworks below it.

## Present

- `UIEvent`: type, subtype and timestamp, with the event type and subtype constants.
- `UIResponder`: the responder chain (`nextResponder`), first responder
  hand-over, action routing through `canPerformAction:withSender:` and
  `targetForAction:withSender:`, the undo manager of the chain, and the
  editing actions, and the touch and motion messages, which go up the chain
  unless an override handles them.
- `UITouch`: phase, tap count, timestamp, type, force and angle values (those
  of a finger), and the location in window coordinates, with the phase,
  touch type and property constants.
- `UIEvent` also carries the touches of a touch event (`allTouches`,
  `coalescedTouchesForTouch:`, `predictedTouchesForTouch:`).
- `UIColor`: RGB, gray and HSB colors and their component getters,
  `colorWithAlphaComponent:`, the `CGColor`, equality, hashing and
  description, the basic colors and the light-appearance system colors.
- Private `_compat` selectors on `UITouch` and `UIEvent` let the code that
  delivers touches (and the tests) make and update them.

## Missing

Everything else: `UIView` and `UIWindow`, so the view- and window-based
parts of touches (`locationInView:`, `view`, `window`, `touchesForView:`) and
`UIGestureRecognizer` are not there yet; presses (`UIPress`, `UIPressesEvent`)
and the press methods of `UIResponder`; `UIColor`'s dynamic and
trait-dependent colors, pattern and named colors, `setFill` and `setStroke`,
`resolvedColorWithTraitCollection:`, and the label, background, fill and
separator colors; `UIFont`; key commands and menu building, input views and
text input, user activities, and every other class and function of UIKit.
