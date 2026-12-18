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

## Missing

Cursors made from an image, and showing any cursor. Everything else. In `NSEvent`: the window, the factory methods, CoreGraphics
events, tablet and touch details, tracking areas, swipe tracking, copying
and coding. In `NSResponder`: the menu, key interpretation and the standard
key bindings, and error presentation. And every other class of AppKit:
`NSWindow`, `NSView`, `NSApplication` and the rest.
