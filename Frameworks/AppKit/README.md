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
- `NSGradient`: colors at locations in a color space (sRGB unless given), stops
  kept sorted, a lone color given a twin, `interpolatedColorAtLocation:`,
  drawing along a line, at an angle across a rectangle or path, between
  circles and radially, and coding.
- `NSShadow`: offset, blur radius and color (black at a third by default),
  `set` on the current context, copying and coding.
- `NSColorList`: ordered named colors made by name and found by name, with
  insertion, replacement, removal and change notifications, and `.clr` files
  in the system's keyed-archive layout (read, written, found in the Colors
  folders and removed).
- `NSColor` secure coding in the archive layout the system reads and writes
  (calibrated, device, gray, CMYK and catalog colors, others with their
  components and color space).
- `NSPasteboard` and `NSPasteboardItem`: named and unique pasteboards in this
  process, change counts, items with flavors, the older type names listed
  next to the current ones, promised data from the owner or a data provider,
  property lists, and `writeObjects`/`readObjects` for strings, URLs and
  pasteboard items.
- Window depths: `NSWindow.Depth.bestDepth`, `availableDepths`, `bitsPerPixel`,
  `bitsPerSample`, `isPlanar`, `colorSpaceName` and
  `NSColorSpaceName.numberOfColorComponents`.
- Image files over ImageIO: `NSBitmapImageRep(data:)`, `imageReps(with:)`,
  `representation(using:properties:)` for TIFF, BMP, GIF, JPEG (with
  `NSImageCompressionFactor`), PNG and JPEG 2000, `tiffRepresentation`, and
  `NSImage(data:)`, `NSImage(contentsOf...)` and `tiffRepresentation`.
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

- Documents: `NSDocument` and `NSDocumentController` with document types
  from the bundle's `CFBundleDocumentTypes`, reading, writing and reverting
  through URLs, file wrappers and data, autosave settings, change counts,
  window controllers and the recent documents list.
- Printing: `NSPrintInfo` with the system's defaults and paper names,
  `NSPrintOperation` writing PDF (to data, a path, or the job's save URL),
  paginating views that give their own page ranges, `NSPrinter` over the
  printing system's printer list, `NSPageLayout`, `NSPrintPanel` and
  `NSHelpManager`. There are no print or page setup dialogs: the panels
  answer at once as if accepted.
- File panels: `NSPanel`, `NSSavePanel` and `NSOpenPanel` with the system's
  defaults, allowed types and their delegate hooks. A panel shows nothing by
  itself: it asks the file chooser the platform installs in
  `AppKitPrivate.FileChoosers.current`, and cancels at once when none is
  installed.
- Workspace: `NSWorkspace` over Launch Services (opening files, URLs and
  applications, default applications, the trash, copies, file system
  information, file labels), `NSWorkspace.OpenConfiguration`, and
  `NSRunningApplication` over the process table.
- `NSSound` over the system audio player: named sounds from the bundle and
  the sound folders, playing, pausing, volume, looping, the delegate,
  coding and the pasteboard.
- Toolbars: `NSToolbar`, `NSToolbarItem` and `NSToolbarItemGroup` with the
  delegate's items, insertion and removal notifications, the configuration
  dictionary and the window's `toolbar`, which loads the default items. The
  toolbar is state only: nothing draws it yet, and there is no
  customization sheet.
- Dock: `NSDockTile` for the application and for windows, the application
  icon and user attention requests. The badge, the picture that `display`
  renders from the content view, attention requests and Dock menu changes
  go to the sink the platform installs in `AppKitPrivate.DockTileSinks.current`;
  the default sink drops them.
- Sharing: `NSSharingService` (block services, and the system's named
  services with the items each takes; Mail starts a message through a
  mailto: address, the others report failure) and `NSSharingServicePicker`,
  which has no picker to show and tells its delegate nothing was chosen.
- Image representations: `NSPDFImageRep` over Core Graphics PDF,
  `NSCustomImageRep`, `NSCachedImageRep`, and `NSEPSImageRep`, which like the
  system's never makes one. The system's named images come at the system's
  sizes and template flags, but blank.

AppKit's headers import QuartzCore's, so `Scripts/build-implemented-framework.sh`
builds the in-repo QuartzCore into the output directory first.

## Missing

The `NSApp` global and the exported string constants, notification names
among them (Swift cannot define data symbols here; the notifications are
posted under their documented names). Modal sessions and sheets,
presentation options, service menus, the real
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
and the key view loop. In `NSWindow`: levels, sheets,
animation, the frame autosave, minimum and maximum sizes as a constraint,
full screen and key equivalents. In
`NSEvent`: CoreGraphics events, tablet and touch
details, swipe tracking, copying and coding. In `NSResponder`: the menu, key
interpretation and the standard key bindings, and error presentation. In `NSImage`:
reading and writing image files (TIFF, PNG and the others), the pictures of
the standard named images and copying, since the repository has no ImageIO. In `NSFont`: metrics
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
Swift subclasses in programs do not inherit the convenience initializers of a
class whose designated initializer is written in Swift (`NSDocument`,
`NSPrintInfo` and others), because that initializer is in the built Swift
module; Objective-C subclasses are not affected. `NSWindow.h` marks `init`
unavailable, which the SDK does not, so `NSSavePanel()` and `NSOpenPanel()`
cannot be written in Swift; use `savePanel()` and `openPanel()`. The
placeholder generator drops the Swift names that the SDK's API notes give
global constants, so the print job dispositions are declared by hand; so are
the toolbar identifiers, which did not import from the placeholders as
members of `NSToolbarItem.Identifier`.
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
the classes that adopt them in the SDK, and the script also writes a body
for each required member of those protocols that the class or a class above
it does not already answer, so that a class that conforms answers every
required message; a body stops the program with a message naming it. A
class that adopts `NSCoding` therefore has a required `init(coder:)` for its
Swift subclasses, as in the SDK.

The Swift names of types come from the SDK's API notes (`Scripts/appkit-placeholders.py`
reads `AppKit.apinotes` for the classes, protocols, enumerations and typedefs
the placeholders declare) and are written as `swift_name`, `swift_wrapper` and
`swift_bridged_typedef` attributes. What a header cannot carry, a generic
class imported without its parameters, goes into `include/AppKit/AppKit.apinotes`,
which the build copies into the framework's headers. Enumerations the SDK
numbers by target (`NSTextAlignment`, `NSImageResizingMode`) follow
`TARGET_ABI_USES_IOS_VALUES`.

The placeholder classes stay Objective-C. They are 14,000 members printed from
the SDK's headers, with their selectors, nullability, blocks, generics and
out-parameters as the headers state them, and an `@objc @implementation` body
would have to be a hand translation of each. The ones that matter are written
by hand in Swift as the headers are written; when a class gets real behavior,
write its declarations in a hand-written header and its body in Swift, then
run the script again: its entries leave the placeholder files.

`NSLayoutConstraint` and `NSMutableFontCollection` are placeholders here and
classes of lower layers of the system's own libraries, so a test program that
loads both prints "implemented in both"; the class stays here because the
framework must export its class symbol, and the duplicate disappears when the
system's AppKit is not loaded beside this one.

## Swift API

`Sources/Overlay/AppKit.swift` declares the API of the SDK's module interface
that has no Objective-C header: `NSTableViewDiffableDataSource`, `NSDiffableDataSourceSnapshot`,
the notification messages, the suggestion items, `NSView.Invalidations`, the
`NSHorizontalDirection` and `NSVerticalDirection` enumerations, `NSImage` and
`NSColor` initializers from resources and the rest. It started as the output of
`Scripts/stub-interface.py` over the interface (declarations only; its inlinable
bodies are dropped), with these changes: members the hand-written Swift already
has were removed; `appending(_:)` returns a delegate type of its own whose
methods are stubs; the `Transferable` conformances of `NSImage`, `NSSound` and
`NSColor` carry small `DataRepresentation`s (TIFF, audio, an archive), because
an opaque result type cannot be a stub; the notification-message extensions
carry `@available(macOS 26.0, *)` because the build's deployment target is
older than the interface's.

The file imports Swift modules the SDK provides for its declarations:
`CoreTransferable`, `Symbols`, `DeveloperToolsSupport`, `DataDetection`,
`OSLog`, `UniformTypeIdentifiers`, `OpenGL`, `IOKit`, `CoreText` and `Accessibility`.
Those that are Swift-only (`CoreTransferable`, `Symbols`, `DeveloperToolsSupport`)
are kept: the SDK's own Swift API for this framework is declared in terms of
them. The dependency rule is that a framework never imports another framework's
private Swift module (for example, AppKit does not import `CoreDataPrivate`);
the SDK's public modules, Objective-C or Swift, are allowed.

## ABI inventory (Xcode 27.3 SDK)

Before the placeholders, arm64 macOS: 14,477 missing declarations, 54
differing, 4,044 missing symbols.

| Target | Missing declarations | Differing | Missing symbols |
|---|---|---|---|
| arm64-macos | 0 | 9 | 8 |
| x86_64-macos | 0 | 9 | 8 |
| arm64-maccatalyst | 0 | 13 | not built |
| x86_64-maccatalyst | 0 | 13 | not built |

The nine differing declarations are ownership attributes whose storage
cannot match the SDK's without changing behavior: `NSApplication.keyWindow` and
`mainWindow`, `NSEvent.window` and `NSWindow.firstResponder` are `weak` in the
SDK and computed here (Swift cannot declare a computed property `weak`),
`NSCell.controlView` and `NSMenuItem.menu` are `assign`, `NSMenuItem.parentItem`
`assign` and `NSView.window` and `superview` `unsafe_unretained`, where
this framework keeps zeroing weak references so that a view that outlives its
window cannot dangle.

The eight missing symbols are the initializing entry points of eight
`convenience init`s of extensions: `NSColor(resource:)`, `NSImage(resource:)`,
`NSImage(imageLiteralResourceName:)`, `NSAdaptiveImageGlyph(_:)`,
`NSMenuItemBadge(from:)` and three `NSPopUpButton` initializers. The SDK
exports that entry point for these; the compiler here emits only the allocating
one, as it does for the other extension initializers, and no source change found
has made it emit the other.

Mac Catalyst is not built: the Catalyst SDK declares AppKit's `NSColor`,
`NSImage` and `NSAppearance` as unavailable, with UIKit types in their place.
The 13 differences there are those (properties of `UIColor` and `UIImage` type,
protocol lists of `NSColor`, `NSImage`, `NSSliderAccessory` and `NSToolbarItem`),
besides the nine above.
