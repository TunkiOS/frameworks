# UIKit

UIKit as a framework of its own: the Objective-C interface is the headers in
`include/UIKit/`, written for this project from Apple's public documentation, and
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
  UIKit sits on this repository's QuartzCore, listed in `Dependencies`: the
  build script builds it first, into the same output directory, so the
  `QuartzCore` UIKit sees is ours and not the SDK's.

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
- `UIScreen`: the main screen's size in points, scale, native bounds and
  scale, as state a platform layer can configure.
- `UIView`: `frame`, `bounds`, `center` and `transform` held by a `CALayer`
  (`layerClass` picks its class), the view's layer being its delegate with
  implicit animations off; `hidden`, `alpha`, `opaque`, `backgroundColor`,
  `clipsToBounds`, `userInteractionEnabled`, `tag` and `viewWithTag:`; the
  subview tree (`addSubview:`, the `insertSubview:` forms, `exchange…`,
  bring to front and send to back, `removeFromSuperview`, `superview`,
  `subviews`, `window`, `isDescendantOfView:`) with its layers kept in step
  and the hooks `didAddSubview:`, `willRemoveSubview:`, `willMoveToSuperview:`,
  `didMoveToSuperview`, `willMoveToWindow:` and `didMoveToWindow`;
  `hitTest:withEvent:` and `pointInside:withEvent:`; point and rect
  conversion between views (through the layers, so transforms count; `nil`
  is the window, or the topmost view without one); autoresizing masks, the
  flexible parts sharing a change in proportion to their sizes;
  `setNeedsLayout`, `layoutIfNeeded` and `layoutSubviews`;
  `setNeedsDisplay`, `setNeedsDisplayInRect:` and `drawRect:`, called with a
  current context when the layer is displayed (`displayIfNeeded` or
  `_compatDisplayIfNeeded`), its bitmap becoming the layer's contents;
  `drawViewHierarchyInRect:afterScreenUpdates:` and
  `snapshotViewAfterScreenUpdates:` (background colors, contents, placement,
  opacity and clipping of the view and its subviews); `UIView` is a `UIResponder` whose next
  responder is its superview, or the owning responder (`_compatSetOwning…`,
  for a view controller later) when one is set.
- `UIWindow`: a hidden view the size of the screen to start with,
  `windowLevel`, `makeKeyWindow`, `makeKeyAndVisible`, `isKeyWindow` and the
  key window callbacks, `sendEvent:` (a new touch is hit tested in the window
  and goes, with its later phases, to the hit view, up the responder chain
  from there), conversion between windows, and a first responder of its own:
  becoming first responder takes it from the window's previous one, and a
  view that leaves its window resigns.
- `UITouch`: `window`, `view`, `locationInView:` and `previousLocationInView:`;
  `UIEvent`: `touchesForView:` and `touchesForWindow:`.
- Private `_compat` selectors on `UITouch` and `UIEvent` let the code that
  delivers touches (and the tests) make and update them.
- `UIApplication`: the shared application, the delegate protocol with its
  optional lifecycle methods, `applicationState`, `keyWindow`, `windows`
  (by level), `sendEvent:` (touches go to the window they began in, or the
  front visible window containing them), `sendAction:to:from:forEvent:`
  (explicit target, or the first responder and its chain, then the sender's,
  ending at the application and its delegate), `canOpenURL:` and
  `openURL:options:completionHandler:` as state (registered schemes, a list
  of opened URLs). A window's next responder is the application. No run
  loop: the platform layer calls the `_compat` lifecycle methods
  (launch, active, inactive, background, terminate), installs an event pump
  that `_compatPumpEvents` runs, and calls `_compatAdvanceTimeTo:` so gesture
  holds and waits can end.
- `UIViewController`: lazy view loading (`loadView`, `viewDidLoad`,
  `loadViewIfNeeded`, `viewIfLoaded`), the owning-responder link to its view,
  appearance callbacks (driven by `UIWindow.rootViewController` and by
  presentation, forwarded to children), layout callbacks around the view's
  layout, parent and child containment with `willMove`/`didMove`, and
  presentation as state (`presentViewController:`, `dismissViewController…`,
  presented and presenting controllers, a full-screen presentation covering
  the presenter). `UIWindow.rootViewController` puts the root's view in the
  window.
- `UIGestureRecognizer` with its state machine (possible, began, changed,
  ended, cancelled, failed), targets and actions, the delegate protocol,
  `requireGestureRecognizerToFail:`, `cancelsTouchesInView`,
  `delaysTouchesBegan` and `delaysTouchesEnded`, simultaneous recognition,
  and `UIView`'s `gestureRecognizers`, `addGestureRecognizer:` and
  `removeGestureRecognizer:`. `UIWindow.sendEvent:` hands touches to the
  recognizers of the hit view and its superviews before the views see them,
  and cancels or holds back the view's touches as the recognizers decide.
  `UITapGestureRecognizer` (taps and fingers required, a movement and a time
  limit), `UILongPressGestureRecognizer` (duration, allowable movement,
  fingers) and `UIPanGestureRecognizer` (translation, velocity, finger
  counts), `UIPinchGestureRecognizer` (scale and velocity of the gap between
  two fingers), `UIRotationGestureRecognizer` (rotation and velocity of the line
  between two fingers, counting past a half turn), `UISwipeGestureRecognizer`
  (a direction set and finger count), `UIScreenEdgePanGestureRecognizer`
  (edges of the window; a pan limited to one finger) and `UIRectEdge`. The
  pan's finger counts and the tap's counts are kept as given, and the pan's
  maximum starts at the largest 32-bit number, as the system's does.
- `UINavigationController`: the stack as state and containment (`viewControllers`,
  push, pop, pop to a controller or the root, `topViewController`,
  `visibleViewController`), the delegate's will and did show, bar hidden flags as
  values, and `UIViewController.navigationController`. The top controller's view
  is put in place, with the appearance callbacks, while the navigation
  controller is on screen; nothing is drawn or animated.
- `UITabBarController`: the tab list, `selectedIndex` and `selectedViewController`,
  the delegate's should and did select (for a user choice, `_compatUserSelectIndex:`),
  and `UIViewController.tabBarController`; only the selected tab's view is in
  place and takes part in appearance.
- Drawing: the context stack (`UIGraphicsGetCurrentContext`, push and pop),
  image contexts, `UIRectFill`, `UIRectFrame` (which uses the stroke color, as
  the system's does), `UIRectClip`, `UIGraphicsImageRenderer` with its format
  and contexts, and `UIColor`'s `set`, `setFill` and `setStroke`.
- `UIImage`: a `CGImage` with a scale and orientation; drawing with blend mode
  and opacity, as a pattern, and resizable with caps; rendering mode, tint,
  alignment insets; `imageNamed:` over images the program registers
  (`_compatRegisterImage:named:`). No file is read or written.
- `UIBezierPath`: building, transforming, reversing and inspecting paths, fill,
  stroke and clip with width, caps, joins, dashes and fill rule.
- Text: `NSString` and `NSAttributedString` measuring and drawing with font,
  color, kern and paragraph style (alignment, line breaking, spacing, indents),
  set by Core Text; `NSStringDrawingContext`. Swift's factories of paths that
  have initializers are spelled `_compatPath` for Objective-C's sake.
- `UIFont`: the system font (regular, bold, italic, by weight, monospaced),
  named fonts from a small table, families, and metrics from the Core Text
  font. Swift's `UIFont(name:size:)` is spelled
  `UIFont.font(withName:size:)` here.

## Missing

Everything else: `UIWindowLevel` constants, `UIScene` and `UIWindowScene`
(a window has no scene, and `UIApplication` has no scenes, background tasks,
status bar, notifications or `UIApplicationMain`), `UIScreen`'s modes,
brightness and coordinate space, views' content mode, tint, safe area,
constraints and layout guides, view animation, snapshots of a part of a view,
compositing of layer borders, shadows, masks, 3D transforms and sublayers that
are not views, `initWithCoder:`, `multipleTouchEnabled`
and `exclusiveTouch`; presses (`UIPress`, `UIPressesEvent`) and the press
methods of `UIResponder`; view controllers' navigation items, the navigation and tab bars and their
items and appearance, the tab bar controller's more tab, customizing and tab
transitions, the navigation controller's interactive pop gesture,
`hidesBarsOnSwipe`, bar classes and `showViewController:sender:`,
transitions and presentation controllers, nibs and storyboards, rotation,
and the appearance of a child added after its parent appeared; gesture
recognizers other than tap, long press, pan, pinch, rotation, swipe and
screen edge pan (hover, for one), `allowedTouchTypes`, press and event delegate
callbacks, and tap counts of a long press; `UIColor`'s dynamic and
trait-dependent colors, pattern and named colors,
`resolvedColorWithTraitCollection:`, and the label, background, fill and
separator colors; `UIFont`'s font descriptors, text styles and Dynamic Type,
and the `UIFont.Weight` constants as symbols (they are
header constants); image decoding and encoding (`imageWithData:`,
`imageWithContentsOfFile:`, `UIImagePNGRepresentation`), asset catalogs, symbol
and animated images; PDF renderers; wide color in renderers (the range is kept);
the template color of a context whose fill color was set through Core Graphics
and not `UIColor`; text attributes other than those listed, shrinking text to
fit; key commands and menu building, input views and text
input, user activities, and every other class and function of UIKit.

## Known differences in drawing

Compared with the system's UIKit on macOS (Darwin 27.0), Mac Catalyst:
rounded corners are circular arcs, not the system's longer curve; line heights
of some fonts are a point off (Helvetica 12 is 15, not 14), as is the origin of
a one-line bounding rectangle for some; the system font is not tracked, so its
text is a few percent narrower; a truncated line ends at a different letter.

## Portable Swift module

The new UIKitPrivate module contains the portable autoresizing arithmetic used by UIView. Other UIKit implementation areas still need extraction.
