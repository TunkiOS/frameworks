# AppKit

AppKit as a framework of its own, built the way UIKit is: the Objective-C
interface is the headers in `include/<Name>/`, written for this project from Apple's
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
  tracking areas as state.
- Drawing in views: `display`, `displayIfNeeded`, `setNeedsDisplayInRect:`,
  `drawRect:` in a context with the view's coordinates, flip and clip,
  `lockFocus`, `visibleRect`, and
  `bitmapImageRepForCachingDisplayInRect:` with
  `cacheDisplayInRect:toBitmapImageRep:`. A window draws its views over its
  background colour into a bitmap of its own, which a backend takes with
  `_compatRenderedBitmap`; only a visible window draws from the display
  methods.
- `NSTrackingArea`: the rectangle, options, owner and user info of an area.
- `NSWindow`: frame and content rectangles by style, the content view,
  title, style, show and hide, key and main status, the first responder,
  the delegate protocol, the screen, and `sendEvent:` routing of mouse and
  key events. It shows nothing; a platform backend reads the state.
- `NSScreen`: frame, visible frame, scale and name, which a backend sets
  through the `_compat` methods.
- `NSEvent`: `window` (by window number) and `trackingArea`; the factory
  methods for mouse, key and other events, and `subtype`.
- `NSApplication`: the shared application, its delegate, activation policy,
  active, hidden and running state, `windows`, `keyWindow` and `mainWindow`,
  the event queue (`postEvent:atStart:`, `nextEvent`, `discardEvents`),
  `sendEvent:` routing, `sendAction:to:from:` and `targetForAction:` through
  the responder chains, `run`/`stop:` and `terminate:` with
  `applicationShouldTerminate:`. A platform backend feeds it through
  `_compatSetEventSource:`, `_compatSetActive:` and
  `_compatSetTerminationHandler:`; no operating system call is made here.
- `NSMenu` and `NSMenuItem`: the item tree, titles, key equivalents and
  masks, target and action, state, enabled and hidden flags, separators,
  section headers, submenus, copying, change notifications, `update` with
  `NSMenuItemValidation`, and `performKeyEquivalent:`. `NSApplication.mainMenu`.
- `NSColor`: the device, calibrated, sRGB, Display P3, gray and CMYK
  factories, hue/saturation/brightness, the standard colors, and the named
  system colors with their light-appearance values.
- `NSGraphicsContext`: contexts over a `CGContext` and over 8 bit bitmaps,
  the current context and its save/restore stack (kept with CoreGraphics's),
  flipping, antialiasing, interpolation, compositing and pattern phase.
  `NSColor.setFill`, `setStroke`, `set`, `drawSwatch` and `cgColor`.
- `NSBezierPath`: path building, arcs, rounded rectangles, fill, stroke and
  clip, winding rules, line width, caps, joins and dashes, transforms,
  containment, bounds, flattening, reversal and `CGPath` conversion. The
  `NSRectFill`, `NSFrameRect` and `NSRectClip` families and their `CGRect`
  forms in Swift.
- Text: `NSString` and `NSAttributedString` drawing and measuring over
  CoreText, with font, colors, kern, underline, strike through, the paragraph
  style's alignment, wrapping, truncation and spacing, and `NSTextAttachment`
  images.
- `NSImage`: size, the name registry (`imageNamed:`, `setName:`), the list of
  representations, the template flag and the alignment rectangle; images from
  and to `CGImage`, `drawInRect:fromRect:operation:fraction:`,
  `drawAtPoint:fromRect:operation:fraction:` and lock focus.
  `NSImageRep` and `NSBitmapImageRep` hold raw pixel buffers (chunky and planar
  layouts, the 32 byte row rule, 8 and 16 bit samples) with `colorAt`,
  `setColor`, `getPixel`, `setPixel` and `CGImage`. There is no file format
  code.
- `NSFont`: system, bold, weighted, monospaced and user fonts with their
  metrics as state (the system face's metrics scale linearly with size), the
  standard sizes, and equality by name and size.
- `NSCell`, `NSActionCell`, `NSButtonCell`, `NSTextFieldCell`: values and their
  conversions between text and numbers (grouped digits as a control shows
  them), formatter hooks, the state and its next state with the mixed state,
  the editable and selectable coupling, the button type masks and the
  tracking hooks.
- `NSControl`: target and action, tag, enabled, values, `sendAction:to:`,
  `sendActionOn:`, `performClick:`, and following the mouse for cells that ask
  for it.
- `NSButton`: title, state, type (push, switch, radio and the rest), key
  equivalent, bezel state, `performClick:` with radio groups, and the
  factory methods.
- `NSTextField`: value, placeholder, editable and selectable, the delegate
  and the begin, change and end editing notifications, and a reduced editing
  session (below).

AppKit's headers import QuartzCore's, so `Scripts/build-implemented-framework.sh`
builds the in-repo QuartzCore into the output directory first.

## Missing

The `NSApp` global and the exported string constants, notification names
among them (Swift cannot define data symbols here; the notifications are
posted under their documented names). Modal sessions and sheets, dock tile,
presentation options, user attention requests, service menus, the real
effect of hiding and activating, and `applicationShouldTerminateAfterLastWindowClosed:`.
In `NSMenu`: popping up and tracking, the highlighted item, font, identifier,
alternate items, images, attributed titles and coding. In
`NSColor`: the remaining color-space integration and conversions (only the identity and
the catalog values are exact), blended, highlighted and shadowed colors,
pattern colors, dynamic and asset colors, and coding. In drawing: bitmap
contexts of 16 bit, floating point, planar or unpremultiplied pixels, PDF and
EPS output, printing, gradients, shadows, `imageWithSize:drawingHandler:`,
glyph methods of `NSBezierPath`, layer contents and layer drawing (a view is
drawn by its `drawRect:` alone), and `NSWindow` contexts on a screen. In text:
`NSStringDrawingContext`, tab stops, text lists, the Swift `String` forms of
the drawing methods, `NSAttributedString(attachment:)` as an initializer and
`NSLayoutManager`; line heights and pixel placement follow the system's for
the fonts tried and are not exact for every font. `NSEvent.enterExit` events. Reading a component that
a color does not have, or giving a factory a bad kind, gives 0 or nil here
where the Mac raises. `NSView.performKeyEquivalent:` does not reach subviews.
Cursors made from an image, and showing any cursor. In `NSView`: the
frame and bounds change notifications, constraints and
the layout guides, safe areas, the focus ring, tool tips, dragging, snapshots
and the key view loop. In `NSWindow`: levels, sheets, panels, toolbars,
animation, the frame autosave, minimum and maximum sizes as a constraint,
full screen and key equivalents. In
`NSEvent`: CoreGraphics events, tablet and touch
details, swipe tracking, copying and coding. In `NSResponder`: the menu, key
interpretation and the standard key bindings, and error presentation. In `NSImage`:
reading and writing image files (TIFF, PNG and the others), the standard named
images and copying, since the repository has no ImageIO. In `NSFont`: metrics
other than the system face, Helvetica and Menlo, `preferredFontForTextStyle:`,
font descriptors and glyph metrics. In the controls: the
convenience constructors that size a field to its text do not (frames stay
zero), attributed strings and `NSText`, the field editor and `currentEditor`,
tab, escape and arrow keys while editing, sending the action while typing,
`setCellClass:`, `NSColorSpaceName` constants other than the RGB and white
ones, coding, accessibility, and the other controls (`NSImageView`,
`NSSecureTextField`, `NSSlider` and so on). The system's Swift overlay shows
`NSButton` and `NSTextField` factories as initializers and `NSFont(name:size:)`
and `NSImage(named:)` as initializers; here they are class methods
(`NSButton.button(title:target:action:)`, `NSFont.font(withName:size:)`,
`NSImage.imageNamed(_:)`), because an implemented initializer cannot stand for
a class method. A text field edits as its own first responder, without a
field editor, so `window.firstResponder` is the field while it edits.
And every other class of AppKit.

## Shared color implementation

`AppKitPrivate` exposes platform-independent color conversion and built-in
color-space descriptors for use by the native framework and Linux providers.
The native `NSColorSpace` class exposes the SDK's documented initializer,
property, model and factory interface, using Core Graphics for the underlying
space and ICC profiles. It supports built-in spaces and secure coding; listing
all installed device profiles and full NSColor color-space integration remain
pending.

## Appearance

`AppKitPrivate` shares appearance name resolution and matching. The native
NSAppearance class implements its constructors, standard string constants,
vibrancy, thread-local drawing appearance, nested drawing scopes, and secure
coding of the appearance name. NSApplication, NSWindow and NSView expose
appearance customization and resolve inherited appearances through the
application, window, and view hierarchy. Appearance source changes resolve
dynamically; KVO delivery from an arbitrary custom appearance source and
desktop accessibility integration remain incomplete. Custom appearance-file
loading is also pending; a bundled application receives nil for unsupported
appearance resource requests.

`Scripts/test-appkit-appearance.sh` exercises SDK clients against the system
and standalone implementations.

The shared system color catalog resolves 67 named colors for Aqua, Dark Aqua,
Vibrant Light, and Vibrant Dark drawing appearances, using the standard
appearance palette and default accent color.
`Scripts/test-appkit-color-palette.sh` compares their component values with
the system framework using public SDK calls. Dynamic color providers, legacy tint and color-space interfaces,
color blending, system effects and extended-range exposure are also available.
The system effects use appearance-specific overlay arithmetic; individual
8-bit color components may differ slightly from the SDK's quantization.
`Scripts/test-appkit-color-effects.sh` checks these APIs and HDR headroom.


## Placeholders

`Scripts/appkit-placeholders.py` writes what the SDK's AppKit headers declare
and the hand-written headers do not: `include/AppKit/AppKitPlaceholderTypes.h`
(forward declarations, enums, typedefs, structs), `AppKitPlaceholders.h`
(classes, protocols, categories, functions, constants) and the bodies in
`Sources/Placeholders.m`, which stop the program with a message naming the
method. A placeholder property of a new class is plain stored state. The
exported constants are defined in `Sources/PlaceholderData.m` with the values
read from the installed library's data symbols. Members the hand-written
headers already declare are never emitted; those a hand-written superclass
declares are declared without a body, so the superclass answers. Categories
on `NSObject` (informal protocols) are declared, hidden from Swift, and have
no bodies. Protocol members missing from hand-written protocols were added in
place. Protocol adoption (`NSCoding`, `NSCopying` and the like) is declared on
the hand-written classes before the methods exist.

When a class gets real behavior, write its declarations in a hand-written
header and its body in Swift, then run the script again: its entries leave
the placeholder files. Missing Swift symbols (`_$s...`, the overlay of the
SDK) are not started.

## ABI inventory (Xcode 27.3 SDK)

Before the placeholders, arm64 macOS: 14,477 missing declarations, 54
differing, 4,044 missing symbols. Now: arm64 5 missing, 46 differing, 1,954
missing symbols; x86_64 5, 50, 1,954. The missing symbols are all Swift overlay
exports. The differing ones are properties whose written attributes (weak,
copy, assign) or width (`NSLineBreakMode` is unsigned in the SDK) differ from
the hand-written headers, and protocol lists of a few classes. The missing
declarations are `+[NSControl setCellClass:]`, the `isSetOnMouseEntered` and
`isSetOnMouseExited` getters of `NSCursor`, and `rotatedFromBase` and
`rotatedOrScaledFromBase` of `NSView` (the headers spell them as properties with
other getter names). Mac Catalyst was not built.
