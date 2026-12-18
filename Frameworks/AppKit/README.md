# AppKit

AppKit as a framework of its own, built the way UIKit is: the Objective-C
interface is the headers in `Headers/`, written for this project from Apple's
public documentation and the SDK's declarations, and every class behind them
is Swift, declared with `@objc @implementation`. A program built against the
SDK sees plain Objective-C classes, so it can subclass them from Objective-C
or Swift.

Build and test, on a Mac with Xcode:

    Scripts/build-implemented-framework.sh AppKit <output directory>
    Scripts/test-implemented-framework.sh AppKit

AppKit builds for macOS (`arm64-apple-macos15.0` by default); `FRAMEWORK_TARGET`
picks another, `x86_64-apple-macos15.0` for Intel.

What the library must keep to:

- The framework's headers, not the SDK's, define `AppKit` while it builds.
- Swift names the SDK's API notes give (`mouseDown(with:)`, `tryToPerform(_:with:)`)
  are set in the headers with `NS_SWIFT_NAME`, since nothing else carries them.
- A property whose getter has another name (`isARepeat`) keeps the property's
  selector in the Swift declaration and names the getter's on its `get`, so
  both the property and the getter exist for the runtime.
- Everything is built over the public interfaces of the frameworks below it.

## Present

- `NSEvent`: the event kinds, masks, modifier flags and phases with their
  values, and the read-only properties of key, mouse, scroll, gesture and
  application events. The base class is an application-defined event with
  every detail zero; a subclass reports its own.
- `NSResponder`: the responder chain (`nextResponder`, not retained), first
  responder hand-over, every event message passed up the chain,
  `tryToPerform:with:`, key equivalents, service requestors and the undo
  manager of the chain.

- `NSCursor`: the standard shapes as shared objects, the current cursor, the
  push and pop stack, counted hiding and the set-on-mouse flags. It holds
  state only; a platform backend shows it.

- `NSView`: frame and bounds with frame and bounds rotation, bounds scale and
  origin, flipped coordinates, the subview tree and its hooks, hit testing,
  conversion of points, sizes and rectangles between views, tags, hiding,
  alpha, layer backing over the QuartzCore layers of this repository,
  autoresizing by the documented arithmetic, the layout and display marks, and
  tracking areas as state. It does not draw.
- `NSTrackingArea`: the rectangle, options, owner and user info of an area.
- `NSWindow`: frame and content rectangles by style, the content view,
  title, style, show and hide, key and main status, the first responder,
  the delegate protocol, the screen, and `sendEvent:` routing of mouse and
  key events. It shows nothing; a platform backend reads the state.
- `NSScreen`: frame, visible frame, scale and name, which a backend sets
  through the `_compat` methods.
- `NSEvent`: `window` (by window number) and `trackingArea`.

AppKit's headers import QuartzCore's, so `Scripts/build-implemented-framework.sh`
builds the in-repo QuartzCore into the output directory first.

## Missing

Cursors made from an image, and showing any cursor. In `NSView`: drawing and
graphics contexts, the frame and bounds change notifications, constraints and
the layout guides, safe areas, the focus ring, tool tips, dragging, snapshots
and the key view loop. In `NSWindow`: levels, sheets, panels, toolbars,
animation, the frame autosave, minimum and maximum sizes as a constraint,
full screen, key equivalents and the application's `NSApplication`. In
`NSEvent`: the factory methods, CoreGraphics events, tablet and touch
details, swipe tracking, copying and coding. In `NSResponder`: the menu, key
interpretation and the standard key bindings, and error presentation. And
every other class of AppKit, `NSApplication` among them.
