# HIToolbox

HIToolbox is the public event and human-interface subframework of Carbon on
64-bit macOS. The current SDK's Carbon umbrella reexports HIToolbox alongside
ApplicationServices, CommonPanels, Help, ImageCapture, Ink, OpenScripting,
SecurityHI and SpeechRecognition.

The initial native module implements event creation, copying and retain
counts, typed parameter storage, numeric coercion, event timestamps, event
queues with posting priorities, duplicate rejection and removal, thread-local
event loops, waiting for events, repeating and one-shot timers with suspend,
reschedule and removal, Core Foundation run-loop integration, handler registration and dispatch with
continuations, and secure-input nesting state. It also implements Text Input Sources, with Graphite’s U.S. keyboard layout
and a Unicode layout resource accepted by SDK UCKeyTranslate. The C
interfaces use the 64-bit SDK's OSType, ByteCount and ItemCount layouts.
GraphiteEvents supplies the event values, reference identity, queue ownership
and secure-input state. HIToolboxPrivate supplies the portable thread loop
and coercion integration.

Text Input Sources work on every platform the package builds for. The model
lives in HIToolboxPrivate: the installed sources, which are enabled, the
selected keyboard source and any selected palette or ink sources, the order
keyboard sources were last used in, and the keyboard layout overrides input
methods set. Selecting, deselecting, enabling and disabling follow the
documented rules and the system's observed answers (each `QUIRK:` names its
test). The U.S. layout, from Graphite, is installed, enabled and selected;
`TISRegisterInputSource` installs, disabled, the input method and modes an
input method bundle's Info.plist describes. Each source is a Core Foundation
object of its own registered type (`TSMInputSource`), one per source for the
life of the process, made in `TextInputSources.c`, which also defines the
property key constants with the strings the system's hold.

The Text Services Manager's document properties work on the application's
default document, which a NULL document stands for; a 64-bit program can make
no documents of its own, so `TSMGetActiveDocument` returns NULL.
`GetApplicationTextEncoding` gives the Mac encoding of the main bundle's
localization, else its development region, else the user's first language.

Not implemented: keyboard layouts other than U.S. (Graphite has no other key
mapping), keyboard layout bundles and `.keylayout` files in
`TISRegisterInputSource` (accepted with no effect), input source icons, the
selection and enable-state change notifications, and sharing the selection
with other processes or the desktop.

The ABI fixture exercises reference lifetimes, copy identity and parameters
against public Carbon APIs on macOS. Desktop input delivery, the platform's
secure-input facility, CF object parameter ownership, complete AppleEvent
coercion, hot-key registration,
HITheme and the remaining HIToolbox interfaces are still pending. The
Carbon umbrella and remaining subframeworks also require native modules.

SwiftPM uses Graphite 0.1.2, which includes EventReference, EventReferenceQueue
and EventTimerSchedule and requires Cacao 0.8.2.

## Layout

- `include/HIToolbox` holds a header for each of the SDK's 59 C headers and 26
  Rez files, with the same declarations, layouts, enumerator values,
  availability and 64-bit visibility, and our own comments. `HIToolbox.h` is the
  umbrella and `include/module.modulemap` the framework's module.
  `HIToolboxDependencies.h` brings in the lower frameworks: the SDK's on Apple
  platforms, and elsewhere swift-corelibs-foundation's Core Foundation, this
  repository's Core Graphics headers and `HIToolboxPortableTypes.h`.
- `HIToolboxPortableTypes.h` declares, off Apple platforms only, the types
  HIToolbox's headers take from frameworks this repository has no portable
  headers for yet (MacTypes beyond Core Foundation, QuickDraw, Apple events,
  Carbon Core, ATS and a few others). Each belongs in its own framework's
  headers once those exist.
- `Sources` holds the implementation: Swift exported with `@c`, plus C files.
  `TextInputSources.c` holds the input source type and the text input
  constants.
- `Tests` holds the C fixtures `Scripts/test-hitoolbox-events.sh` runs
  against the SDK's library and ours on macOS, and `Tests/HIToolboxTests`,
  the package tests of the same C interface on Linux.

## Placeholders

`Scripts/hitoolbox-placeholders.py` reads the SDK's declarations and export
list through `Scripts/abi-inventory` and writes a body for every documented
export the sources do not define yet:

- `Sources/Placeholders.c`: a function that returns `OSStatus` or `OSErr`
  returns `unimpErr`; any other stops the program with a message.
  Functions written only for Apple platforms get a placeholder elsewhere,
  under `#if !defined(__APPLE__)`.
- `Sources/PlaceholderData.c`: every exported constant, with the value the
  installed library holds, read through `dlsym`. Off Apple platforms the
  Core Foundation strings are made when the library loads.

Run it again on a Mac after writing an implementation, and commit its output
with the change; the placeholders shrink as the implementations land. The
binary then exports exactly the SDK's 241 documented symbols on arm64 and
x86_64 macOS (the 960 undocumented exports are deferred).

## Linux

The package builds the C interface on Linux too: `HIToolboxHeaders` (the
headers and the C sources) and the `HIToolbox` Swift target, with no
Objective-C, over the toolchain's Core Foundation and the `CoreGraphics`
headers target. `swift build --product HIToolbox` and
`swift test --filter HIToolboxTests` run there in CI.

## Still placeholders

On macOS every documented function has a body; `Sources/Placeholders.c` has
none left there. On 64-bit Linux, the nine HITheme functions that answer a shape or
measure text return `unimpErr`, until HIShape and Core Text are available
there; on 32-bit Linux only the one that measures text does (see [HITheme metrics and shapes](#hitheme-metrics-and-shapes)).

Windows, dialogs, menus, controls and the other parts of the 32-bit Toolbox
are not in today's 64-bit HIToolbox, so the 64-bit library does not export
them; the [32-bit Linux](#32-bit-linux-i386-and-ppc) libraries have the
[Menu Manager](#menu-manager) and placeholders for the rest.

## HIObject and geometry

`HIToolboxPrivate` models HIObject (`HIObjectModel.swift`): a registry of
classes, over GraphiteViews' `ObjectClasses`, with abstract and singleton
classes; objects constructed from the base class down, each class's handler
installed on the object's target with the instance data its construct
handler returned; the initialize event sent through those handlers; and
delegates installed before or after an object, which see the events sent to
its target in that order. `Sources/Objects.swift` exports the C interface:
each `HIObjectRef` is a Core Foundation instance of its own registered type
(`Sources/ObjectRuntime.c`), so `CFRetain` and `CFRelease` manage it, and its
last release sends the destruct event. The application, dispatcher and
monitor targets belong to objects made on first use. The 32-bit Toolbox
objects are built on the same model: a `MenuRef` is such an object, and the
windows and views are to be.

`CoordinateSpaces.swift` places HIGeometry's spaces relative to 72-dpi global
points. The screen spaces are always known, at a scale factor of 1; window
and view spaces are placed by resolvers their owner registers, and a value in
a space nothing places is left as it is, as the system does for 64-bit
programs. `MenuTracking.swift` holds the menus open while tracking, which
`GetMenuTrackingData` reports; nothing opens menus in 64-bit HIToolbox, so it
reports that none is open.

Not implemented, for want of the service behind them:

- `HISearchWindowShow`: there is no Spotlight window; it checks its arguments
  and returns `unimpErr`.
- `HIDictionaryWindowShow`: there is no dictionary panel; it does nothing.
- `HIObjectCreateFromBundle`: no entry point for a bundle's object is
  documented, so it returns `cfragNoSymbolErr` (`paramErr` without a bundle).
- `HIObjectPrintDebugInfo` sends its event to every handler and then prints
  its own summary of the object to standard output, not the system's text.

## HITheme metrics and shapes

The theme's measurements are implemented: `GetThemeMetric`, the menu
measures (`GetThemeMenuItemExtra`, `GetThemeMenuSeparatorHeight`,
`GetThemeMenuTitleExtra`), `CopyThemeIdentifier`, and every
`HIThemeGet*` function that answers a rectangle, shape, position, value,
font type or text color, with `HIThemeHitTestTrack` and
`HIThemeHitTestScrollBarArrows`. The model lives in HIToolboxPrivate's
`Theme` folder, apart from drawing: `ThemeMetrics.swift` (metrics, menu
spacing, font types, brush text colors), `ThemeGeometry.swift` (rectangles
and edge rules), `MetricsControls.swift` (buttons, tabs, tab panes, menus,
grow boxes), `MetricsWindows.swift` (window frame regions and hit testing),
`MetricsTracks.swift` (scroll bars, sliders, progress bars) and
`MetricsText.swift` (text dimensions apart from the font engine).

The values are those of today's 64-bit theme, recorded by calling the
system's HIToolbox through its public functions on macOS 27.0.1. The
`ThemeMetricsABI`, `ThemeShapesABI`, `ThemeTracksABI` and `ThemeTextABI`
fixtures compare our library with the system's on macOS, and
`HIToolboxPrivateTests` pins the model everywhere.

Known differences from the system:

- Shapes are rectangles. The system's buttons, tabs, windows and thumbs have
  rounded corners; ours give their bounding rectangles.
- Button kinds 31 and from 35 on stop the system's process; ours answer
  `paramErr`. Kinds 7, 11, 12, 25 and 34 follow the rules the system uses at
  30 points tall and more, not the ones it uses for smaller buttons.
- Window regions model the grow box, collapsed and widget attributes and
  refuse attribute bits from 14 up, as the system does; other attribute bits
  (the title text, dirty and toolbar flags) do not change our regions.
- A right-to-left scroll bar's thumb shape can sit a point off the system's
  when the thumb's travel splits exactly in half.
- A mini slider pointing down measures a point narrower at its maximum
  value than the system's.
- `HIThemeGetTextDimensions` measures with Core Text's UI fonts and
  matches the system for the fixture's strings; other strings may break or
  truncate differently.
- On 64-bit Linux there is no HIShape or Core Text yet: `HIThemeGetButtonShape`,
  `HIThemeGetMenuBackgroundShape`, the tab and tab pane shapes,
  `HIThemeGetTrackThumbShape`, `HIThemeGetWindowShape` and
  `HIThemeGetTextDimensions` return `unimpErr` there. Every rectangle,
  position, value and hit test works on Linux. The 32-bit library has the
  shapes, from our 32-bit HIServices.

## HITheme drawing

The HITheme drawing calls paint in the caller's `CGContextRef`:
`HIThemeDraw*` for every piece (backgrounds, buttons, segments, tabs and
panes, frames, group boxes, headers, placards, separators, splitters,
grabbers, wells, tick marks, focus rings, chasing and pop-up arrows, menus and
the menu bar, tracks and their tick marks, scroll bar delimiters, window
frames, title bar widgets and grow boxes), `HIThemeDrawTextBox`,
`HIThemeSetFill`, `HIThemeSetStroke`, `HIThemeSetTextFill`,
`HIThemeBrushCreateCGColor`, `HIThemeApplyBackground`, `HIThemeBeginFocus`
and `HIThemeEndFocus`.

The look is GraphiteAppearance's flat theme, not Apple's artwork: each piece
is a few areas of flat color in whole pixels, in the theme's brush colors,
framed in the frame color and highlighted in the selection blue where it is on
or selected. `HIToolboxPrivate`'s `ThemePieceDrawing` decides the areas from
the draw info, `ThemeCanvas` turns them into Core Graphics calls (save, set
the fill color, fill rectangles, restore), and the exported functions make
those calls. With `kHIThemeOrientationInverted` a piece is turned over within
its rectangle. The errors, and the cases that draw nothing and answer noErr,
follow the system's, observed with `Tests/ThemeDrawingABI.c`.

Core Graphics and Core Text are called through the symbols the process has,
so where no Core Graphics library is loaded (Linux, today) the drawing calls
answer `unimpErr`; calls that need no context still answer as the system
does. `HIThemeDrawTextBox` sets text with Core Text in a theme font's UI
font, or the info's own font for `kThemeSpecifiedFont`, in the context's fill
color; `kThemeCurrentPortFont` uses the system font, there being no current
port. `HIThemeBeginFocus` and `HIThemeEndFocus` only save and restore the
context: no focus ring is drawn around what is drawn between them.

The label, content and title rectangles the drawing calls give come from the
engine's shapes: a button's content bounds, a window's title text region,
and for tabs, menu titles and menu items the rectangle passed in.

## Events, input state and Apple event interaction

Written from Apple's documentation and from black-box programs run against
the system's Carbon on macOS 27.0.1, which `Tests/EventInputABI.c` also runs
against:

- Queue searches: `AcquireFirstMatchingEventInQueue`,
  `FindSpecificEventInQueue`, `FlushSpecificEventsFromQueue`, and
  `FlushEvents`, which removes the main queue's keyboard events a classic
  mask selects (mouse events match no mask, as observed).
- User cancel: `IsUserCancelEventRef` (escape, or command with the period
  key), `CheckEventQueueForUserCancel` (removes the request and the input
  events ahead of it) and `IsCmdChar`, on Graphite's U.S. layout. That
  layout has no option characters, so a key with option held matches none.
- The dispatcher target passes what its handlers leave to the application
  target; a user event is `GetCurrentEvent` meanwhile, and its chord or
  modifiers become `GetCurrentEventButtonState` and
  `GetCurrentEventKeyModifiers`.
- Input state (`GetCurrentButtonState`, `Button`, `GetCurrentKeyModifiers`,
  `GetKeys`, `HIGetMousePosition`, `LMGetKbdType`, `LMGetKbdLast`): the window
  server's through Core Graphics' event source state on macOS; on Linux,
  what a host reports to `HardwareInput.state`, empty otherwise, and an ANSI
  keyboard.
- `KBGetLayoutType`, `LMGetKeyThresh`, `LMGetKeyRepThresh` and
  `HIMouseTrackingGetParameters` answer the observed values; the user's own
  key repeat settings are not read.
- `CreateEventWithCGEvent` and `CopyEventCGEvent` convert key, mouse,
  scroll, tablet and gesture events and keep the Core Graphics event with the
  Carbon one. On Linux there is no Core Graphics event to read:
  `CreateEventWithCGEvent` returns `paramErr` and `CopyEventCGEvent` NULL.
- Hot keys (`RegisterEventHotKey`, `UnregisterEventHotKey`) are kept per
  process. Nothing captures the key from other programs, so a registered key
  is never pressed unless a host reports it through `HotKeys.deliver`.
  `CopySymbolicHotKeys` returns an empty array: the desktop's symbolic hot
  keys are not read. The symbolic hot key mode stack is kept, and changes
  nothing outside the process.
- `SetSystemUIMode` and `GetSystemUIMode` keep the mode; no menu bar or Dock
  is hidden.
- `ProcessHICommand` sends `kEventCommandProcess` to the application target,
  the user focus here; a command from a menu, control or window is not
  handled, as observed.
- `DebugPrintEvent` and `DebugPrintMainEventQueue` describe events on
  standard error, in our own format.
- The 32-bit build's other debugging calls, in
  `Sources/Debugging32.swift` over `DebugListing` in the private module,
  describe things in our own words too, what is inside something
  indented under it: `DebugPrintWindow`, `DebugPrintControl`,
  `DebugPrintControlHierarchy` (a window's root control and all under
  it), `DebugPrintDialogInfo` and `DebugPrintEventQueue` on standard
  error (`DumpControlHierarchy` writes the same in a file);
  `DebugPrintWindowList`, `DebugPrintWindowGroup` and
  `DebugPrintAllWindowGroups` on standard output, where the headers say
  the first two print.
- `DebugSetEventTraceEnabled` and `DebugTraceEvent` choose the events
  that are described on standard error as the event dispatcher gets
  them, and `DebugPrintTracedEvents` lists them. Events sent straight to
  another target aren't traced. `DebugTraceEventByName` keeps a name and
  lists it, and traces nothing: which events a name stands for isn't
  documented.
- `DebugFlashWindowVisRgn` and `DebugFlashWindowUpdateRgn` flash nothing.
- Apple events: the interaction level, `AEGetTheCurrentEvent`,
  `AESetTheCurrentEvent`, `AESuspendTheCurrentEvent` and
  `AEResumeTheCurrentEvent` are tracked here. On macOS, and in the 32-bit
  Linux library, which links the Apple Event Manager, `AESend` handles an
  event addressed to the process itself at once, through the handlers
  installed with the Apple Event Manager, and passes any other to
  `AESendMessage`; the idle and filter procedures are not called.
  `AEInteractWithUser` always returns `errAENoUserInteraction`, since there
  is no desktop to bring the application forward on. `AEResetTimer` cannot
  reach a sender's timer (`procNotFound`). `AEProcessAppleEvent` finds no
  high-level event waiting (`noOutstandingHLE`) and `AEProcessEvent` no
  Apple event in the Carbon events made here, since Apple events arrive
  through the Apple Event Manager's own run-loop source. The 64-bit Linux
  build links no Apple Event Manager: there `AESend` reports no handler
  (`errAEEventNotHandled`).
- The required Apple events, in the 32-bit Linux library. A program started
  with files gets the open documents event in place of open application, if
  it has a handler for it: nothing here hands a program files the way the
  Finder does, so whatever starts it names them in the environment variable
  `CARBON_OPEN_DOCUMENTS`, paths with a colon between them, one not from the
  root being under the working directory. The variable is ours. The event's
  direct object is a list of file references (`typeFSRef`) for the files
  that are there, which the Apple Event Manager also gives as file URLs
  (`typeFileURL`), and as no other type. The program gets
  the launch event once: `RunApplicationEventLoop` sends it to the
  handler installed for it as the loop starts, or, for a program with its own
  loop, `WaitNextEvent` gives a high-level event (class in `message`, ID in
  `where`) after every other event, and `AEProcessAppleEvent` on that record
  sends it. `RunApplicationEventLoop` installs a quit Apple event handler
  where the program has none, which asks the application to quit
  (`kEventAppQuit`); a Quit command nothing else handled goes to the quit
  event's handler. No other program sends events. The order of these steps is ours, unchecked on a Mac.

## 32-bit Linux (i386 and ppc)

The 32-bit HIToolbox of Mac OS X 10.5 exported 2,845 symbols (the same on
i386 and ppc), against 241 documented ones on 64-bit macOS today. Windows,
menus, controls, HIView, the data browser, toolbars, dialogs, lists, help,
TextEdit, MLTE, the Text Services Manager, the Appearance Manager, scrap and
drag are 32-bit only. This API is built as Linux libraries for i386 and ppc,
for loaders that run 32-bit Mac programs on Linux. There is no 32-bit
Mach-O build.

### Layout

- `ABI/Extras32.txt`: what the libraries export beyond the 32-bit export
  list, with why.
- `include/HIToolbox/HIToolboxDeclared32.h` (generated): the current SDK's
  32-bit-only HIToolbox declarations that our headers do not carry yet:
  functions, data, typedefs, records and enumerators. `HIToolbox.h` includes
  it in 32-bit builds off Apple platforms.
- `include/HIToolbox/HIToolboxPortableTypes32.h` (generated): the lower
  frameworks' types those declarations name that Linux has nowhere else
  (QuickDraw's `Pattern`, `PixPat` and `Picture`, Carbon Core's `FSRef` and
  `AliasRecord`, `ProcessSerialNumber`, and a few Core Graphics types our
  Core Graphics headers lack). `HIToolboxPortableTypes.h` includes it in
  32-bit builds.
- `Sources/Placeholders32.c` and `Sources/PlaceholderData32.c` (generated):
  a body for every 32-bit export that the 64-bit list does not cover and the
  sources do not define. They compile only when `__LP64__` is not defined and
  the platform is not Apple's, so 64-bit builds are unchanged.
- `Tests/Layout32.c` (generated): the size and alignment the 32-bit SDK gives
  each generated record, checked when the library is built.
- `Tests/Load32.c`: a program that loads the library and calls into it.
  `Scripts/test-hitoolbox-32.sh` links it with a stand-in for the Core
  Foundation calls the library imports, until a 32-bit Core Foundation exists.

### Generation

`Scripts/hitoolbox-placeholders.py` writes the 32-bit files after the 64-bit
ones, which stay as they were. It parses the current SDK's headers for
`i386-apple-macos10.13`, where the sections 64-bit builds leave out are
visible, and our own headers the same way. Anything our headers declare is
left out of the generated header, and anything the sources define is left
out of the placeholders, so both shrink as the 32-bit groups work.
Records are emitted with the packing their 32-bit layout needs.

Placeholders:

- 4 functions declared in the current SDK: those returning `OSStatus`
  or `OSErr` return `unimpErr`, the others stop the program.
- 695 functions the current SDK no longer declares: `void Name(void)`
  bodies that stop the program, until their declarations are known.
- 45 declared data symbols, zero-initialised: their values cannot be read
  from today's 64-bit library, which does not export them. The 18 undeclared
  ones are pointer-sized zeros.

The 32-bit export list is read with `nm` from a 32-bit SDK's HIToolbox
stub library on the machine that runs the generator, named by
`--export-stub` or `HITOOLBOX_32_STUB`
(`<32-bit SDK>/System/Library/Frameworks/Carbon.framework/Versions/A/Frameworks/HIToolbox.framework/Versions/A/HIToolbox`).
Nothing from the stub is stored in the repository. Without one, the
generator leaves the 32-bit files as they are.

### ABI

The libraries present the 32-bit C interface with Linux's symbol names
(no leading underscore: a Mach-O loader drops Mach-O's when it binds) and,
as far as compiler flags can, Darwin's calling convention:

- i386: `-freg-struct-return`, since Darwin returns structures of 1, 2, 4
  or 8 bytes in `eax:edx` and Linux through memory (`TEGetPoint` and
  `LLastClick` return a `Point`); `-march=i686 -msse2 -mfpmath=sse`, since
  every Intel Mac has SSE2. Arguments are passed on the stack alike.
- ppc: big-endian on both, and structures come back through memory on both.
  `-fsigned-char`, since `char` is signed on Darwin. Arguments are not passed
  alike when they include a structure by value (Darwin in general-purpose
  registers, Linux by a pointer to a copy), a `double` or `float` (Darwin
  skips general-purpose registers for them) or a 64-bit integer (Linux
  aligns it to a register pair). 91 of the 32-bit exports take such
  arguments (62 a structure, 21 floating point, 6 a 64-bit integer); the
  loader moves them, as it does for every other library on ppc.
- Records use Carbon's two-byte packing where the 32-bit SDK does;
  `Tests/Layout32.c` checks every generated record.

### Building

On Linux with clang and lld (as the `swift:6.4` image has them) and the
target's C library from the cross packages (`libc6-dev-i386-cross`,
`libc6-dev-powerpc-cross`, and `binutils-powerpc-linux-gnu` for ppc, which
links with binutils' ld):

    Scripts/build-hitoolbox-32.sh i386      # .build/hitoolbox-32/i386/libHIToolbox.so
    Scripts/test-hitoolbox-32.sh i386       # Load32 under qemu-i386

and the same with `ppc` (under qemu-ppc). CI does both for both.

With the Swift targets, over a prebuilt Swift SDK for the target (CI uses
the `swift-sdk-latest` bundle of
[swift-linux](https://github.com/MillerTechnologyPeru/swift-linux), with the
host Swift of the version it was built with, 6.4.4):

    SWIFT_SDKS_PATH=<bundles> Scripts/build-hitoolbox-32-swift.sh i386    # .build/hitoolbox-32-swift/i386/libHIToolbox.so
    SWIFT_SDKS_PATH=<bundles> Scripts/test-hitoolbox-32.sh i386 --swift   # Load32 over the SDK's sysroot

SwiftPM builds `HIToolboxPrivate`, with Graphite, as `libHIToolboxPrivate.so`
and the HIToolbox targets, whose objects make `libHIToolbox.so`. The ABI flags
above go to the C targets and to the Swift compiler's Clang alike, so the
functions the Swift sources export use the same convention as the C ones.
`Load32` built with `HITOOLBOX_SWIFT` also calls some of those functions,
with the SDK's own Swift runtime and Core Foundation. swift.org's compiler
cannot build ppc: it has no Swift calling convention for 32-bit PowerPC, and
its lld links calls there that do not run. ppc builds with swift-linux's own
host toolchain (`host-swift-latest`), which has both, named by
`SWIFT_TOOLCHAIN`; that toolchain was built on Ubuntu 24.04, and the SDK's
ppc libraries for the G4, so `Load32` runs there under qemu's 7400 processor.

The export check needs the 32-bit stub library, so it runs where one is at
hand, not in CI:

    HITOOLBOX_32_STUB=<stub> Scripts/check-hitoolbox-32-abi.sh .build/hitoolbox-32/i386/libHIToolbox.so

It reports 0 missing and 0 extra on both; the 1,696 functions the Swift
sources export are counted apart (`--with-swift` counts them, for the
library with the Swift targets).

The C-only library leaves Core Foundation unlinked; its `Load32` stands in
for the one Foundation symbol its constant strings name.

### Menu Manager

`HIToolboxPrivate`'s `MenuManager.swift` keeps a menu's Carbon state over a
GraphiteMenus menu: items numbered from 1 with item 0 standing for the menu
itself, the classic item syntax, enabling, command keys (`hMenuCmd` for an
item with a submenu), invalidation and size. Its menu list keeps the menu
bar, the submenus inserted with `hierMenu`, the root menu, and the command
and key searches, which go through submenus from the root menu or the bar.
`Sources/Menus.swift` exports the 156 functions in 32-bit builds off Apple
platforms: each `MenuRef` is an HIObject, so `RetainMenu`, `ReleaseMenu`
and `CFRelease` manage it and its last release takes it out of the menu
list. The list has a reference of its own to each menu in it. What an item holds by reference (its submenu, and a title icon that is
a Core Foundation object) is retained while it holds it.
`Sources/MenuItemData32.swift` has `CopyMenuItemData` and
`SetMenuItemData`, and
the color table calls, which do nothing.

Menus are drawn and tracked on the main screen: `MenuDisplay`, in the
private module, draws the bar and the open menu into the screen's pixels
with GraphiteMenus' painter and runs its tracker, putting back what a menu
covered when it closes. `DrawMenuBar` and `HiliteMenu` draw the bar;
`MenuSelect` and `PopUpMenuSelect` take mouse events from the main queue
until a release chooses an item or nothing, and `ContextualMenuSelect` pops
the program's menu up at the click. Their limits:

- the layout is our own (titles from 10 pixels in, each as wide as its text
  and the theme's 18 pixels; a menu under its title), not measured from a
  Mac; icons aren't drawn, and submenus aren't opened;
- the screen's pixels aren't the windows' buffers, so what a menu covers
  and puts back is only what was drawn on the screen itself;
- no Carbon events are sent while a menu is tracked, and
  `ContextualMenuSelect` adds no system or Help items, so with no menu it
  answers `userCanceledErr`;
- a click on a title leaves its menu open for the next click only when the
  release came as a mouse event; with nothing reporting events, tracking
  ends with no choice.

`GetMenu` reads a 'MENU' and the 'xmnu' of the same ID, and `GetNewMBar` the
menus of an 'MBAR', through CarbonCore's Resource Manager and GraphiteMenus'
readers; `RegisterMenuDefinition` gives the definition for an MDEF ID.
`AppendResMenu` and `InsertResMenu` add the names of the resources in the open
files, in their order. What isn't done:

- 'mctb' color tables aren't read, and `GetMCEntry` answers NULL;
- `InsertFontResMenu` and `InsertIntlResMenu` don't filter by script, and add
  only fonts that are resources of the open files;
- `FlashMenuBar` does nothing (tracking runs inside the selecting call).

`MenuKey`, `MenuEvent` and `IsMenuKeyEvent` find items by their command
keys; `IsShowContextualMenuClick` and `IsShowContextualMenuEvent` answer for
a Control-click (or, for an event, the secondary button).

### Window Manager

The Palette Manager's calls on windows that the 32-bit HIToolbox exports
(`SetPalette`, `NSetPalette`, `GetPalette`, `ActivatePalette`, `AnimateEntry`,
`AnimatePalette`, `DisposePalette`) are the shared Graphite library's, beside
the rest of its Palette Manager: this library defines none of them, and a
program finds them through the library it is built over. A window keeps the
palette it is given; no display's colors change for it.

`HIToolboxPrivate`'s `WindowManager.swift` keeps a window's Carbon state
over a GraphiteWindows window, which has the geometry, the order of the
windows, their regions, zooming, collapsing and updates: what Carbon adds
is kept beside it (properties, the modified state, the highlight, the
default and cancel buttons). Its window list is one GraphiteWindows window
manager over a 640 by 480 screen, the size of QD's main screen, with
Mac OS X's 22-point menu bar. `Sources/Windows.swift` exports 86 functions
in 32-bit builds off Apple platforms: each `WindowRef` is an HIObject, so
`RetainWindow`, `ReleaseWindow` and `CFRelease` manage it; `DisposeWindow`
hides it and gives up the caller's reference, and the last release takes it
out of the list. `NewWindow` and `NewCWindow` take the classic procIDs that
GraphiteWindows' classic definitions know, and ignore the storage given.

A window's port is a 32-bit QD graphics world over the window's own buffer,
made by QD (`NewGWorldFromPtr`) when it is first asked for, so what QD draws
through `GetWindowPort` is the content GraphiteWindows keeps. Resizing the
content gives it a new buffer, and the port is made again over it the next
time it is asked for; a port kept from before keeps its old buffer, which
lives as long as the window, so drawing into it is harmless but unseen.
Between `BeginUpdate` and `EndUpdate` the port's visible region is the
bounding box of what needs drawing.

`Sources/WindowGroups.swift` exports the 26 window group calls over
`HIToolboxPrivate`'s `WindowGroups.swift`: groups the program makes, in a
tree under one root, and the one each window class has, made when first
asked for at the Core Graphics level Mac OS X gives that class. A window is
in its class's group until `SetWindowGroup` moves it; releasing a group's
last reference returns its windows to their classes' groups and its groups
to its parent. The levels are kept and answered; the order of the windows
is still GraphiteWindows', by class.

`Sources/WindowTracking.swift` exports the tracking calls, the region calls
and the calls with HIGeometry arguments, 15 in all. `DragWindow`,
`GrowWindow`, `ResizeWindow`, `TrackBox` and `TrackGoAway` take the main
event queue's mouse events until the button comes up, and give each
position to GraphiteWindows' `WindowDrag`, `WindowGrow` and box tracking;
with no host reporting input the button is up, so they end where they
began. `GetWindowRegion` and `GetGrayRgn` build QD regions of
GraphiteWindows' regions, one rectangle at a time. `SetWindowAlpha` and the
resize limits are kept for the host and for `GrowWindow`.

`Sources/WindowRelations.swift` exports 50 more over `HIToolboxPrivate`'s
`WindowRelations.swift` and GraphiteWindows' placement:
- sheets (`ShowSheetWindow` hangs one from its parent's content, window
  modal to it), modality and `HIWindowIsDocumentModalTarget`;
- drawers, which open beside their parent's edge (the one asked for, the
  preferred one, or the left if there is room, else the right) and close at
  once, never passing through opening or closing;
- the user focus, activation scopes, and floating windows hidden and shown
  as a set;
- `ConstrainWindowToScreen`, `HIWindowConstrain` and the positioning bounds,
  for the one screen below the menu bar;
- `FindWindowOfClass`, `HIWindowFindAtLocation` and the structure widths;
- `ZoomWindowIdeal` and the ideal user state;
- `InvalWindowRgn` and `ValidWindowRgn`, which take a QD region's
  rectangles through `QDRegionToRects`;
- the content color, the screen update count, and the transitions, which
  end at once without animating.

`Sources/WindowSettings.swift` exports 28 more over `HIToolboxPrivate`'s
`WindowSettings.swift` and GraphiteWindows' class attributes:
- `SetWindowClass`, which keeps a window's look and attributes, and
  `HIWindowChangeClass`, which converts among documents, palettes and
  movable modals and drops the attributes the new class can't have;
- `GetAvailableWindowAttributes` and `HIWindowIsAttributeAvailable`;
- window numbers (`HIWindowGetCGWindowID`, given when first asked for, and
  `HIWindowFromCGWindowID`), changed features, availability, sharing, the
  backing location (always main memory), the scale mode (always unscaled)
  and the content border;
- `SetWindowPic` and `GetWindowPic`, which keep the picture but draw
  nothing with it;
- `PaintOne` and `PaintBehind`, which erase the clobbered part of each
  window's content and add it to what the window must draw; `CalcVis`, `CalcVisBehind` and `ClipAbove`, which
  have nothing to do since Graphite keeps the visible regions itself; and
  `DrawGrowIcon`, since the frame draws the grow box.

`Sources/WindowProxy.swift` exports 18 more:
- window proxies, kept as the program gives them: an alias, an FSSpec,
  an FSRef, or a creator and type for a file not yet saved, each
  replacing the others, and the proxy's icon;
- `TrackWindowProxyDrag`, `BeginWindowProxyDrag`,
  `TrackWindowProxyFromExistingDrag`, `HIWindowTrackProxyDrag` and
  `EndWindowProxyDrag`, over the Drag Manager. A proxy set with an FSSpec
  puts an `'hfs '` flavor in the drag, with no file type or creator; the
  others add no flavor. A modified window's file can't be dragged
  (`windowWrongStateErr`), and a press let go where it began answers
  `errUserWantsToDragWindow`; how long a real press must wait isn't
  documented, so any move drags the proxy. The standard frame draws no
  proxy icon, so the outline is a 16-pixel square in the title bar's middle;
- `IsWindowPathSelectClick`;
- `DragGrayRgn` and `DragTheRgn`, over GraphiteWindows' region drag,
  which follow the mouse and answer the distance without drawing an
  outline;
- `GetWindowStructurePort`, which gives the window's own port: Graphite
  draws the frame, and there is no port for it;
- `GetNewCWindow` and `GetNewWindow`, which read the `'WIND'` resource of an
  ID through the 32-bit CarbonCore's Resource Manager (the library links
  `libCarbonCore.so`) and make a classic window of it.

- `CreateCustomWindow`, `ReshapeCustomWindow` and the `WindowDefUPP` calls:
  a window whose frame the program's own definition function gives, over
  HIToolboxPrivate's `CustomWindowDefinition`. The function is sent
  kWindowMsgInitialize, kWindowMsgCalculateShape, kWindowMsgGetRegion,
  kWindowMsgGetFeatures, kWindowMsgHitTest and kWindowMsgCleanUp. The frame's
  size is learnt from its structure and content regions at creation and at
  each reshape; what it doesn't answer is the standard definition's. A
  `WindowDefSpec` of a procID makes a classic window; one of an object class
  or a view answers unimpErr.

- `RegisterWindowDefinition`: `NewCWindow`, `NewWindow` and the 'WIND'
  calls make a window of the registered function for a procID that isn't a
  standard one, with its variation code.

`Sources/WindowContent32.swift` has what a window's content is erased with
(`SetWindowContentPattern` over the content color, or the procedure of
`InstallWindowContentPaintProc`, which may leave a part to the Window
Manager), `ScrollWindowRect`, `ScrollWindowRegion` and `CloneWindow`. The
content is erased by `PaintOne` and `PaintBehind` only. Scrolling erases the
part uncovered to the port's background whatever the options, as QD's
`ScrollRect` does, and adds it to the update region when the caller doesn't
take it. `Sources/LowMemory32.swift` has the low-memory setters, whose
values are kept but change nothing else.

`Sources/Views32.swift` has the HIView calls about a view's place in the
hierarchy, state, values, ID, attributes and text. A view is a control here.
What the reference leaves open follows Mac OS X 10.5.8, as recorded in
`ControlViewTests`. `Sources/ViewGeometry32.swift` has those about frames,
coordinates, hits and order, with compositing windows and without, recorded
in `ViewGeometryTests`, and `Sources/ViewLayouts32.swift` those about layout,
features and turning drawing off, recorded in `ViewLayoutsTests`.
`Sources/ViewFocus32.swift` moves the focus through the hierarchy, over
Graphite. `Sources/ViewDisplay32.swift` marks what is to be drawn of a
compositing window, recorded in `ViewDisplayTests`, and draws it as the event
loop is about to wait; a program gets no update events for such a window. The
calls that change a view still draw it at once. `Sources/ViewMouse32.swift` has
clicks and tracking areas. `Sources/Shapes32.swift` has the calls that give or take
HIServices' shapes, which it reads as regions and makes from them.
`Sources/ViewContent32.swift` has views' best sizes, text layout and images. Of the
standard controls only the segmented view works out a best size, a text's vertical flush and truncation
are taken but not drawn, `HIViewSetTextFont` takes only NULL, and an IconRef is
kept but not retained. `Sources/SegmentedView32.swift` has the segmented view,
over Graphite's segmented control. Its segments' height, margins and look are
our own, and their images are kept but not drawn. `Sources/ComboBox32.swift` has
the combo box, over Graphite's. Its list is a menu that is open only while the
user chooses from it: it isn't shown as the user types, its size is kept but
not used, and `HIComboBoxSetListVisible` answers `unimpErr` for showing it.
`Sources/SearchField32.swift` has the search field. Its icons are our own. It and
the combo box send `kEventTextAccepted` for Return and Enter, and when changed
text loses the focus; the other text field events aren't sent.
`Sources/ScrollView32.swift` has the scroll view, whose bars are ordinary scroll
bar views in it, 15 pixels wide by our choice. `Sources/ImageView32.swift` has
the image view, which keeps its image and settings but doesn't draw or scroll
the image. In a compositing window nothing draws outside the views it is in.
`Sources/Toolbars32.swift` and `Sources/ToolbarItems32.swift` have the toolbar
and its items: the delegate is asked for items, per-window attributes, menus and
commands work, and a program can register its own class of item. No toolbar is
drawn in its window, so its items can't be clicked, and there is no
configuration sheet. A view given with `HIWindowSetToolbarView` is kept, shown
and hidden as a state, and released, but isn't put in the window either. A toolbar that saves its configuration doesn't, as the
format of its preferences isn't documented.
`Sources/DataBrowsers32.swift`, `Sources/DataBrowserViews32.swift` and
`Sources/DataBrowserItemData32.swift` have the data browser: items, containers,
columns, sorting, the selection, editing by calls and the user's arrangement.
`Sources/DataBrowserTracking32.swift` draws it, as a list or in columns, and
handles clicks, double clicks, scroll bars, keys, custom columns and contextual
menus. Icons are left out, as nothing here draws an IconRef, and a relative date
is shown as any other. A slider can't be dragged, the list doesn't scroll as the
mouse is dragged past its end, and the drag and help callbacks are kept but not
called. How dates are written, and when a second click starts editing, are our
own choices. The spaces in its cells
(`DataBrowserGetMetric`), and result codes the documentation doesn't name, are
our own choices, and so is what is in `GetDataBrowserUserState`'s dictionary: one
from Mac OS X isn't understood. The two accessibility calls aren't written.
A view starts from a control the Control Manager made. A compositing window's
close, zoom and other title bar buttons aren't views. In any other
window, controls made before there is a root control are in no view.

`Sources/TextView32.swift` has `HITextView`: a Multilingual Text Engine object
shown in a view, which takes the focus, keys and clicks, scrolls in a scroll
view and has the edit text tags the header lists. Its background color is kept,
but any color draws as white, since nothing here reads a `CGColorRef`, and until
one is set the getter answers NULL though white is drawn. Only
`kEventTextAccepted` of the text field events is sent.
`kHITextViewClassID` is still a placeholder.

`Sources/Archives32.swift` has `HIArchive`, over HIToolboxPrivate's
`ObjectArchive`: values by key, objects that encode and decode themselves by
their events, shared objects stored once, and custom data for classes a program
doesn't have. The data is a binary property list, as the header says, but how it
is laid out isn't documented and is our own, so an archive from Mac OS X isn't
understood. The Toolbox's own views and menus don't archive themselves, and the
initialization parameters in custom data aren't passed on. The Accessibility
API isn't here, so an object's being ignored for it is only kept.

A program can register its own class of view over `kHIViewClassID`.
`Sources/ViewClass32.swift` makes its objects, which are hidden views in no
window until the program puts them in one, and sends their handlers the control
events to initialize, draw, hit test, track, focus, reach data and give regions.
It also sends the handlers of any control the events about its changes: its value, title, highlighting, state, frame, window and
subviews. A view draws in the current port, whose coordinates are its own in a
compositing window. There the drawing event also has a Core Graphics context
(`kEventParamCGContextRef`) with the view's coordinates, y downwards, and the
part to draw as a shape (`kEventParamShape`) beside the region and the port
(`kEventParamGrafPort`). The context
draws in a copy of the view's part of the port, and the smallest rectangle
around the pixels it changed is put in the port when the handlers are done: so
what a handler draws with QuickDraw stays, but for what lies inside that
rectangle, and a context kept after the event draws nothing. Outside a
compositing window the event has neither. A view is asked for its parts as
regions, not shapes. A view that doesn't answer a hit test has no part there.

`Sources/MenuItemViews32.swift` keeps a menu's fonts, its items' attributed text
and the views made for items. Graphite draws menus itself, in the system font,
so none of these shows: `HIMenuGetContentView` gives no view, an item's view is
made and kept but isn't put in the open menu, and `HIMenuViewGetMenu` is always
NULL. `HIMenuSetSelection` and `CancelMenuTracking` do work on an open menu.
`EraseMenuBackground` and `ScrollMenuImage` work on the current port, and answer
`paramErr` when given a `CGContextRef`.
`Sources/Accessibility32.swift` gives the English names of roles and actions.
`Sources/AccessibilityElements32.c` makes the elements of Carbon objects: an
object and a 64-bit identifier as one Core Foundation object, equal to another
of the same two, which gives them back. An element names its object and
doesn't keep it alive, which is ours. No program watches the interface here,
so `AXNotificationHIObjectNotify` tells no one. For the same reason what
`HIObjectSetAuxiliaryAccessibilityAttribute` and
`HIObjectOverrideAccessibilityContainment` are given is kept with the
object, retained until it is replaced or the object goes, and read by no
one: an object here has no default handling of the accessibility events.
`AXUIElementCreateWithDataBrowserAndItemInfo` makes the element of a part
of a data browser, and `AXUIElementGetDataBrowserItemInfo` reads the part
back in either version of the record. Which identifier a part has is ours:
its place in the order the parts were first asked for. A part described
without a row and a column has them as zero, and the browser isn't asked
whether it has such an item.
The theme's sound calls succeed and are silent.

`Sources/ApplicationState32.swift` keeps the menus of the Dock's tiles, though
there is no Dock to show them, and `Sources/DockTiles32.swift` gives QuickDraw
ports and Core Graphics contexts to draw the tiles in, whose drawing goes
nowhere. A tile's context draws in the same 128 by 128 pixels as its port. An
image a program makes the tile, or puts over it, is kept and not shown. A second
`BeginQDContextForApplicationDockTile` or `BeginCGContextForApplicationDockTile`
before the end of the first answers NULL, which is our own choice.

`Sources/Images32.c` draws a `CGImageRef` the right way up in a view's context,
makes the disabled and selected looks of one (half transparent, and darkened by
half: looks of our own, which a Mac's haven't been compared with), and makes an
image of a pixel map and its mask. `Sources/ViewImages32.swift` makes the image
of a view from the pixels it draws in its window, so a view in no window has
none, and nothing a view draws outside its bounds is in it.
`HIViewFlashDirtyArea` flashes nothing. `HIViewGetThemeTextInfo` and the grow
box view's transparency stay placeholders: there is no grow box view here. `ApplicationState32.swift` also answers the focus and a
window's theme brush.
`WindowPathSelect` pops up the program's own menu; the menu of the folders a
window's file is in isn't made, and asking for it answers `userCanceledErr`.

`Sources/WindowMenu32.swift` has the standard Window menu. It lists the windows
with `kWindowInWindowMenuAttribute` by title, and is brought up to date when the
menus are tracked or searched for a command. The standard application handler
carries out its commands, and those that go through the windows or stack them.
`Sources/FontMenus32.swift` has the standard font menu and MLTE's over it. The
families come from the Font Manager, in the order of their names, and
`AppendResMenu` lists them for `'FOND'` and `'FONT'`. With
`kHierarchicalFontMenuOption`, a family of several styles has a submenu of them,
put in the menu list; the names of the styles are our own, and choosing the
family itself is the plain style. `UpdateStandardFontMenu` answers `paramErr`
for a menu with no fonts put in it, which isn't documented. MLTE's menu has the
submenus too, and choosing from it needs a text object with the focus.
`Sources/Notifications32.swift` has `NMInstall` and `NMRemove`: nothing is
shown, and the response is called from the main event loop at once.

Not yet written: proxy drags that need the Drag Manager,
toolbars, drawing custom frames (kWindowMsgDraw), and the other calls with Core
Graphics arguments. How a window is described in a collection isn't documented,
nor is the `'wind'` resource, which is one flattened, so
`StoreWindowIntoCollection`, `CreateWindowFromCollection` and
`CreateWindowFromResource` answer `unimpErr`.

`HIAboutBox` shows a window with the application's name, version and copyright.
The strings come from the strings file the options name, the options, or the
application's information, in that order. Its size and layout, and that a second
call replaces the first box, are our own. The standard application handler shows
it for `kHICommandAbout`.

### Control Manager

The 32-bit Control Manager keeps each window's controls in GraphiteControls'
`ControlList`, with Carbon's embedding hierarchy, and HIToolboxPrivate's
`ControlRegistry` keeps what the C interface hands out. A `ControlRef` is an
HIObject. Written so far:

- `NewControl` for the standard definition IDs (push buttons, checkboxes,
  radio buttons, scroll bars, pop-up menus), `CreatePushButtonControl`,
  `CreateCheckBoxControl` and `CreateRadioButtonControl`;
- `DisposeControl` and `KillControls`, which dispose of embedded controls
  with their containers; a window's controls go with it;
- the 16- and 32-bit settings, the reference value, the action procedure,
  titles, bounds, moving and sizing;
- visibility, activity (a control in an inactive container is latent),
  enabling and `HiliteControl`'s states;
- `CreateRootControl`, `GetRootControl`, `EmbedControl`, `AutoEmbedControl`
  and the calls that walk the hierarchy;
- `FindControl` and `TestControl`, which pass over hidden and inactive
  controls;
- control IDs and command IDs;
- `DrawControls`, `Draw1Control`, `UpdateControls` and
  `DrawControlInCurrentPort`, which draw with GraphiteControls' look (the
  theme's buttons and the Platinum scroll bar) in the window's port; the
  calls that change a shown control draw it again, and hiding, moving or
  disposing of one erases it and asks the window to draw the place again;
- `TrackControl` and `HandleControlClick`, over HIToolboxPrivate's
  `ControlTrack`: a part is pressed while the mouse is over it, a scroll
  bar's arrows and pages call the action procedure while held, its thumb
  follows the mouse, and checkboxes and radio buttons made to toggle do.

- `GetNewControl`, from a `'CNTL'` resource read through the 32-bit
  CarbonCore and GraphiteControls' reading of its layout;
  `CreateScrollBarControl` and the view size; `GetControlKind`;
- control properties, kept as windows' are;
- keyboard focus, which edit text and user panes take: `SetKeyboardFocus`,
  `GetKeyboardFocus`, `ClearKeyboardFocus`, `AdvanceKeyboardFocus` and
  `ReverseKeyboardFocus`. It needs a root control, and moves in the order
  the controls were made, as the reference says, not by their places, as
  later headers do. No focus events are sent;
- `CreateEditTextControl` and `CreateEditUnicodeTextControl`, with the
  text, password, selection, character count, locked, single line and key
  filter data tags. Our own choices: the plain text tags give a password's
  bullets, the character count is four bytes, and moving the focus to a
  control selects its text. The text is MacRoman and wraps without
  scrolling; there is no inline input. The validation procedure is kept and never called, since no edit
  menu command reaches the control, and the other tags aren't supported;
- `HandleControlKey`, for edit text. With the standard window handler a
  click gives edit text the focus and keys are typed into it, but not
  those held with Command. Tab doesn't move the focus: that is left to the
  program.

- user panes, whose drawing and hit-testing procedures are set as control
  data and called with the window's port current; primary and secondary
  group boxes, which hold other controls; static text, its text set as
  bytes or a Core Foundation string. Their look is GraphiteControls'.

- control font styles: `SetControlFontStyle`, the style records given to
  the calls that make text controls, and the font style tag of the kinds
  whose headers have it. A theme font named by a meta font brings its own
  size and face, only static text has colors, and a control made with the
  window's font variation is in its window's font while its style has no
  flags. A list box's cells are drawn in its style's font. Our own
  choices: a `NULL` style is `paramErr`; without a justification text is
  set at the left; a list box's cells keep their size when its font
  changes. A dialog's font table resource isn't read.

- controls that show something, their look GraphiteControls' over the
  theme: `CreateSeparatorControl`, `CreatePlacardControl`,
  `CreateWindowHeaderControl`, `CreateChasingArrowsControl`,
  `CreateProgressBarControl`, `CreateLittleArrowsControl` and
  `CreateDisclosureTriangleControl`, with their kinds for
  `GetControlKind`;
  - little arrows act for as long as an arrow is held, and keep the
    increment as control data for the action procedure to read;
  - a disclosure triangle made to toggle itself opens and closes;
    `SetDisclosureTriangleLastValue` keeps the last value;
  - chasing arrows are drawn still, an indeterminate progress bar is drawn
    as a bar at its value, and a disclosure triangle doesn't animate;
  - a disclosure triangle's title is kept only when it is to be drawn.

- sliders: `CreateSliderControl`, along the longer side of its bounds,
  with `HISliderGetThumbOrientation`, `HISliderSetThumbOrientation`,
  `HISliderGetTickMarkCount` and `HISliderSetTickMarkCount`. The thumb
  follows the mouse and the value changes as it moves; the live tracking
  procedure is kept as the action procedure. A click in the track answers
  its page part and moves nothing. The slider calls answer `paramErr` for
  a control that isn't a slider, which is a guess;
- `CreatePopupArrowControl`: an arrow in its direction and size, hit
  nowhere;
- `CreateRadioGroupControl`: its maximum is the number of controls
  embedded in it and its value the place of the one that is on. Setting
  the value, or a click on a button in it, turns that button on and the
  others off. When a button leaves, the group keeps the one that was on,
  or goes to 0 if that one left. Every control embedded in it counts,
  radio button or not;
- `CreateCheckGroupBoxControl`: a group box with a checkbox for its title.
  The whole title row answers a click, which is wider than the checkbox
  and its title;
- image wells: `CreateImageWellControl`, `GetImageWellContentInfo`,
  `SetImageWellContentInfo` and `SetImageWellTransform`. Content that is a
  picture handle or a `PICT` resource is drawn inside the well: at its own
  size in the middle, or shrunk to the well's inside when it is larger
  (our choice of placement). Other content (icons, images) is kept and
  read back, and not drawn; so is the transform;
- `CreatePictureControl`: the picture stretched over the control, from a
  picture handle or a `PICT` resource; `paramErr` for other content. The
  `kControlPictureHandleTag` data reads and sets the handle;
- `CreateIconControl`: the control with its content, transform and
  alignment kept. The icon isn't drawn;
- bevel buttons: `CreateBevelButtonControl` with a small, normal or large
  bevel. A click leaves a push button's value alone, flips a toggling
  one's, and turns a sticky one on until the program sets it to 0. A
  picture given as content is drawn in the middle, under the centered
  title. `GetBevelButtonContentInfo`, `SetBevelButtonContentInfo`,
  `GetBevelButtonMenuValue`, `SetBevelButtonMenuValue`,
  `GetBevelButtonMenuHandle`, `SetBevelButtonTransform`,
  `SetBevelButtonGraphicAlignment`, `SetBevelButtonTextAlignment` and
  `SetBevelButtonTextPlacement` keep and read back their settings. Not
  done: the button's menu isn't shown on a click, icons aren't drawn, the
  alignment and placement settings don't move anything, and pressed
  contents aren't offset. Sticky wins when both behaviors are asked for,
  which is a guess; so is `errDataNotSupported` from these calls for
  another kind of control;
- tabs: `CreateTabsControl`, with tabs on any side, `GetTabContentRect`
  and `SetTabEnabled`. The value is the tab in front, from 1, and the
  first tab is in front at first. A click on a tab answers the tab's
  number as its part and brings the tab to the front; a disabled tab
  answers nothing. The control holds other controls, and showing only the
  front tab's is left to the program. Not done: the tabs' icons, mini
  tabs (drawn as small), titles turned along tabs on a side (a title is
  drawn level where it fits), and the tab data tags. The sizes of the tabs
  and the content rectangle are our own, nothing recorded giving the
  Mac's; a new control's first tab being in front, and the part a tab
  answers, are guesses.

  A picture's bytes are read when the content is set, so a picture changed
  afterwards shows once it is set again. The image well calls answer
  `errDataNotSupported` for another kind of control, which is a guess.

What a control can be asked:

- `FindControlUnderMouse`: the frontmost visible control a point is in,
  active or not, with the part it would answer or 0. The root control
  answers for nothing, which is a guess;
- `GetControlRegion`: a part's rectangle; the structure and content meta
  parts are the whole control, and a part the control hasn't is an empty
  region;
- `GetBestControlRect`: the control's own rectangle and no baseline, the
  answer for a control that works out no best size. None here does;
- `GetControlFeatures`: the features this library gives the control
  (embedding, data access, live feedback, radio behavior, get region),
  not the Mac's own list for each kind;
- `GetControlClickActivation`: always activate and ignore the click,
  which is a guess;
- `SetControlSupervisor`, `SetControlDragTrackingEnabled`,
  `IsControlDragTrackingEnabled`,
  `SetAutomaticControlDragTrackingEnabledForWindow` and
  `IsAutomaticControlDragTrackingEnabledForWindow` keep and read back
  their settings; nothing acts on them yet;
- `GetControlPopupMenuHandle`, `GetControlPopupMenuID`,
  `SetControlPopupMenuHandle` and `SetControlPopupMenuID`: a pop-up
  button's menu and its ID; other kinds only keep them;
- `CreateRelevanceBarControl`;
- `CreatePopupButtonControl`: its menu is the one in the menu list with
  the ID, or, for -12345, one given later with the menu tags of
  `SetControlData` (`'mhan'`, `'omrf'`, and `'mnid'` for an ID). Its values
  number the menu's items from 1, and the button shows the chosen item's
  text. `TrackControl` opens the menu with the chosen item's corner at the
  button's and takes a choice as the value. Our own choices: with no menu
  the range is 0 to 0; `TrackControl` answers the part hit for a choice
  and 0 for none; the title and its width, justification and style aren't
  drawn; the extra height and check-current tags are kept and do nothing;
  an owned menu isn't released with the control;
- `CreatePushButtonWithIconControl`: a push button. The icon content and
  its alignment are kept, the icon isn't drawn, and no data tag reads
  them back;
- `CreateDisclosureButtonControl`: the theme's arrow button, halfway down
  the control's rectangle, its arrow pointing down while closed and up
  once disclosed; one made to toggle itself turns over when a click ends
  in it;
- `CreateRoundButtonControl`: the theme's round button, normal or large;
  another size is `paramErr`, which is our choice. The content and the
  size read back through their tags; the content isn't drawn, and setting
  the size tag doesn't change the button drawn.

- `CreateClockControl` and the clock definition IDs of `NewControl`: a
  time or a date in fields, set with its arrows, with the up and down
  arrow keys, by typing digits, or by typing A or P for the half of the
  day. `SetKeyboardFocus` focuses a field, and `AdvanceKeyboardFocus` goes
  through them. The date reads and is set as a `LongDateRec` or a
  `CFAbsoluteTime`, in whole seconds, and `kEventClockDateOrTimeChanged`
  is sent when the user changes it. A live clock is drawn again by
  `IdleControls`; it can't be edited, even without the display-only flag,
  for this library never sets the system's clock. Our own choices: the
  twelve-hour time and the month, day and year in that order; the sizes
  of the fields; how fast a held arrow repeats; that stepping a field
  leaves the others alone, but for a day the month is too short for; and
  `paramErr` for a type that doesn't exist. The animating tag is kept and does nothing;
- `CreatePopupGroupBoxControl`: a group box with a pop-up button for its
  title, which works as `CreatePopupButtonControl`'s does and takes a
  menu with `'mhan'`. The title shows only while no item is chosen; the
  button's width is our own. The title and frame rectangle tags aren't
  supported.
- `CreateScrollingTextBoxControl` and its definition IDs: the text of a
  `'TEXT'` resource, with a scroll bar, or scrolling itself as
  `IdleControls` is called: after the first delay, by the amount at each
  later one, and from the top again once the end has shown for as long as
  the first delay. The delays, the amount, the contents and whether it
  animates are its data tags. The `'styl'` resource isn't read. Our own choices: a resource that isn't found
  leaves the box empty; an arrow scrolls a line, and the bar beside the
  thumb what shows less a line.
- `CreateListBoxControl` and its definition IDs: a list of the List
  Manager's in a control, described by the arguments or by the `'ldes'`
  resource the value names, in a dialog's items too. The control answers for its list's scroll
  bars, and `TrackControl` and `HandleControlClick` do `LClick`'s work,
  answering part 24, or 25 for a double click. One that sizes itself is
  made as high as whole cells. The list, whether the last click was a
  double click, the key filter and the definition's ID are its data tags.
  Our own choices: the frame is a pixel
  wide; a value of 0, or a resource that isn't found, makes a list of one
  column with no rows and no scroll bars; an arrow key moves the selection
  a cell and scrolls to show it.

- `CreateCustomControl`, and `RegisterControlDefinition` for `NewControl`
  and `GetNewControl`: controls drawn, hit and tracked by the program's own
  definition function, which is sent the messages the reference describes
  for the features it says it has. Its first values come from a collection,
  whose tags the Control Manager reads before the function is told to
  initialize the control. `SendControlMessage`, the data handle,
  `HandleControlSetCursor`, `HandleControlContextualMenuClick`,
  `HandleControlDragTracking` and `HandleControlDragReceive` go to it too.
- `SetControlColorProc`, `SetUpControlBackground` and
  `SetUpControlTextColor`: a control's own color procedure, or the nearest
  container with a special background (a user pane's background procedure
  among them), or the window's content color.
  Our own choices: a registered definition's control has `NewControl`'s
  arguments even if the collection leaves them out, a control with the
  program's definition has the kind 0, 0, and a drop on a control that takes
  none is `dragNotAcceptedErr`.

`RegisterToolboxObjectClass` registers an HIObject class over
`kHIViewClassID`, and `CreateCustomControl` makes controls of one. Its handler
is sent the control's events, and is told to initialize it with the collection
given. Windows and menus of such a class aren't made.

Not yet written: the definitions of a
dialog's 'CNTL' items, the ghost and live feedback messages,
and `kControlMsgSubValueChanged`. `DragControl` follows the mouse as
`DragGrayRgn` does, with no outline, and moves the control when the button
is let go.

A user pane's focus, key, tracking, idle and activation procedures are
called when it was made with their features, with its window's port
current. A pane with no focus procedure can't be focused.

### Dialog Manager

A DialogRef is its window's WindowRef. GraphiteDialogs keeps each dialog's
items, their text, the default and cancel items and the ParamText strings,
and draws the items; HIToolboxPrivate's `DialogModel` keeps what the C
interface hands out for them. Written:

- `NewDialog`, `NewColorDialog` and `GetNewDialog`, the last from a
  `'DLOG'` and its `'DITL'` read through the 32-bit CarbonCore; control
  items' `'CNTL'` resources are read the same way. Each control item gets
  a ControlRef of the window's, so the Control Manager draws, finds and
  tracks it. `DisposeDialog`, and the dialog's end with its window;
- `GetDialogWindow`, `GetDialogFromWindow`, `GetDialogPort`,
  `SetPortDialogPort`;
- items: `CountDITL`, `GetDialogItem` (a control's ControlRef, a text
  item's handle of its text, a user item's procedure), `SetDialogItem`,
  `GetDialogItemAsControl`, `FindDialogItem`, `HideDialogItem`,
  `ShowDialogItem`;
- text: `GetDialogItemText`, `SetDialogItemText`, `SelectDialogItemText`,
  `GetDialogKeyboardFocusItem`, `ParamText`, `GetParamText`;
- `SetDialogDefaultItem`, `SetDialogCancelItem` and their getters,
  `SetDialogTracksCursor`;
- `DrawDialog` and `UpdateDialog`: GraphiteDialogs' drawing, then user
  items' procedures with the dialog's port current.

- events, over the [original Event Manager](#original-event-manager):
  `ModalDialog` runs the front-most dialog until an event involves an
  enabled item. The program's filter sees each event first; without one,
  the standard filter (`StdFilterProc`, `GetStdFilterProc`) maps Return
  and Enter to the default item, and Escape and Command-period to the
  cancel item. `DialogSelect` updates and activates the dialog, tracks a
  clicked control, focuses a clicked text item, and passes keys to the
  focused text item, where GraphiteDialogs edits the text. `IsDialogEvent`
  answers for the window the event names, else the front one;
- alerts: `Alert`, `StopAlert`, `NoteAlert` and `CautionAlert` show an
  `'ALRT'` and its `'DITL'` at the stage HIToolboxPrivate's `AlertStages`
  has reached, placed as alerts are on the main screen. `GetAlertStage`
  and `ResetAlertStage` read and reset that stage. `StandardAlert` lays
  its buttons out with GraphiteDialogs. `GetStandardAlertDefaultParams`,
  `CreateStandardAlert` and `RunStandardAlert` do the same in two steps
  with Core Foundation strings: the alert is made hidden, then shown, run
  and disposed of. Its help button, position, flags and icon are read and
  not acted on;
- the item list, over GraphiteDialogs: `AppendDITL` and
  `AppendDialogItemList` add an item list's items over the dialog, to its
  right, below it or from one of its items, and the dialog grows to hold
  them; `ShortenDITL` takes items off the end. `InsertDialogItem` puts an
  item anywhere in the list and `RemoveDialogItems` takes items out of it;
  the other items are renumbered and keep their controls and handles. The
  reference doesn't say what the handle given with a new item is: here it is
  what `GetDialogItem` gives for the kind, a text item's text (which becomes
  the dialog's) or a user item's procedure, and a button's title.
  `MoveDialogItem` and `SizeDialogItem` move and size an item and its
  control;
- `GetDialogTextEditHandle` gives a TextEdit record with the text and
  selection of the editable item that has the focus, as they were when it
  was asked for; the dialog doesn't keep its text in the record;
- `SetDialogTimeout`, `GetDialogTimeout`: `ModalDialog` answers the item
  on the first null event after the seconds have passed with no other
  event, and the countdown starts again. The item isn't drawn as pressed;
- `SetModalDialogEventMask`, `GetModalDialogEventMask`: the mask
  `ModalDialog` asks for events with. Until it is set it is every event
  but disk-inserted and operating-system ones, which is a guess from the
  reference naming those two as left out;
- `DialogCut`, `DialogCopy`, `DialogPaste` and `DialogDelete`: the Edit
  menu's commands on the selection of the edit text item with the focus,
  through TextEdit's private scrap, the one `TECopy` and `TEFromScrap`
  use. Copying an insertion point empties the scrap, as `TECopy` does
  here; pasting stops at an item's 255 characters. A dialog with no
  focused edit text does nothing.

Standard sheets (`CreateStandardSheet`, `CloseStandardSheet`) are standard
alerts in a sheet window. Their buttons are commands: one closes the sheet and
is sent on to the program's target. Return, Enter, Escape and Command-period
work as in an alert. The help button isn't made, and nothing is animated.
`AutoSizeDialog` never makes anything shorter; sheets and
`CreateStandardAlert`'s alerts are sized the same way. `SetDialogFont` is for
the text items of later dialogs, not for their controls' titles.

Not yet written: alert sounds (there is no `SysBeep`) and the alert kinds'
icons; icons and pictures.

### Appearance Manager

The 32-bit Appearance Manager draws with QuickDraw in the current port.
GraphiteAppearance gives each piece as areas of the theme's colors, which
are filled there. Written:

- the plain pieces: window headers, placards, edit text and list box
  frames, group boxes, separators, modeless dialog frames, tab panes, tick
  marks, wells, focus rings (`DrawThemeFocusRect`, `DrawThemeFocusRegion`);
- buttons: `DrawThemeButton`, which calls the erase and label procedures,
  `GetThemeButtonRegion`, `GetThemeButtonContentBounds`,
  `GetThemeButtonBackgroundBounds`;
- tabs: `DrawThemeTab`, with its title procedure, and `GetThemeTabRegion`;
- menus: `DrawThemeMenuBarBackground`, `DrawThemeMenuTitle`,
  `DrawThemeMenuItem` with their procedures, `DrawThemeMenuSeparator`,
  `GetThemeMenuBackgroundRegion`;
- pop-up arrows, chasing arrows, standalone size boxes and their bounds;
- colors: `SetThemePen`, `SetThemeBackground`, `SetThemeTextColor`,
  `GetThemeBrushAsColor`, `GetThemeTextColor`;
- the scroll bar and check box styles, the appearance client calls (every
  program draws with the theme), and the drawing state:
  `GetThemeDrawingState`, `SetThemeDrawingState`,
  `DisposeThemeDrawingState`, `NormalizeThemeDrawingState`.

- tracks: `DrawThemeTrack` and its tick marks, `HitTestThemeTrack`, the
  track's bounds, drag rectangle and thumb region, the thumb's position
  from an offset or a region, and the live value; a scroll bar's arrows
  (`GetThemeScrollBarTrackRect`, `HitTestThemeScrollBarArrows`, and
  `DrawThemeScrollBarArrows`, whose arrows `DrawThemeTrack` draws);
- window frames: `DrawThemeWindowFrame` with its title procedure,
  `GetThemeWindowRegion`, `GetThemeWindowRegionHit`;
- theme text: GraphiteAppearance's `ThemeFont` names each font's size
  and style (the family is the system font's here), and its `ThemeText`
  breaks and cuts the text, which QuickDraw measures and draws in Mac OS
  Roman in the current port. `GetThemeFont`, `UseThemeFont`,
  `GetThemeTextDimensions` (the baseline is the first line's, from the
  bottom of the last), `DrawThemeTextBox` (aligned and kept inside the
  rectangle; a CGContext is refused with `paramErr`), `TruncateThemeText`
  (at the end or, with `truncMiddle`, in the middle) and
  `GetThemeTextShadowOutset` (no shadow);
- the rest of the drawing: `DrawThemeTitleBarWidget` (the frame's
  drawing cut to the widget's region), `DrawThemeStandaloneNoGrowBox`,
  `DrawThemeMenuBackground`, and `DrawThemeScrollBarDelimiters`, which
  has nothing to draw since the scroll bars draw their own edges;
- backgrounds and colors: `ApplyThemeBackground` (each kind's face
  brush, active or not), `SetThemeWindowBackground` (the window's content
  color), `SetThemeTextColorForWindow` (dialog text, active or not), and
  `GetThemeAccentColors` (`themeHasNoAccentsErr`);
- `SetThemeCursor` checks the cursor and returns `themeBadCursorIndexErr`
  for one the theme lacks, but has no pointer to change here yet.
  `SetAnimatedThemeCursor` does the same for the cursors that can
  animate (the watch, the counting hands and the spinning one) and
  refuses the rest;
- `IsThemeInColor` answers true and `IsValidAppearanceFileType` false,
  always, as the headers say they do on Mac OS X.

Not yet written: `DrawThemeTextBox` in a CGContext, sounds, and the theme
collection calls.

### Original Event Manager

The original Event Manager's records are made from the main queue's
Carbon events, as Mac OS X makes them (HIToolboxPrivate's
`ClassicEventConversion`), after the events `PostEvent` posted, which wait
in GraphiteEvents' classic queue. Written:

- `WaitNextEvent`, `GetNextEvent`, `EventAvail`: posted events first,
  then the main queue's in order, then an update event for the front-most
  shown window that needs drawing, again until `BeginUpdate` and
  `EndUpdate` clear it. Carbon events that make no record go to their
  handlers as the calls take them. `WaitNextEvent` gives a mouse-moved
  event when the mouse is outside the region it is given, and waits in
  the main event loop, so its timers fire;
- `PostEvent` and `SetEventMask`, whose mask starts without key-up events;
  `CheckUpdate`;
- `ConvertEventRefToEventRecord` and `IsEventInMask`: mouse buttons and
  movement, keys, windows' updates and activation, and the application's
  activation;
- `GetGlobalMouse`, `GetMouse`, `StillDown`, `WaitMouseUp`; `GetDblTime`
  and `GetCaretTime` answer half a second, with no setting to read;
- `TrackMouseLocation`, `TrackMouseLocationWithOptions` and
  `TrackMouseRegion` wait for a mouse down, up, move or drag, or a change
  of the modifier keys, in the main queue, and answer what happened and
  where in the port's coordinates: a window's content's for a window's
  port, global for any other. A mouse-up stays in the queue when the
  option asks. The reference has the place global for the call with
  options and local for the other; here both are the port's. When the
  event loop quits during a wait the answer is `eventLoopQuitErr`, which
  is a guess.

Not yet written: high-level events (`kHighLevelEvent`) and the activate
events the Window Manager's own activation would post.

### Application event loop

`Sources/ApplicationEventLoop32.swift` exports 12 functions over
`ApplicationRun` in the private module:

- `GetWindowEventTarget` and `GetControlEventTarget` answer the event
  target of the window's or the control's object, the one
  `HIObjectGetEventTarget` answers; `GetUserFocusEventTarget` answers one
  target of its own;
- `RunApplicationEventLoop` takes each event from the main queue and
  sends it to the dispatcher target, which passes what it leaves to the
  application target, until `QuitApplicationEventLoop`. It installs the
  standard application handler, which acts only on what every other
  handler leaves: a Quit command (`kHICommandQuit`) sends the application
  `kEventAppQuit`, and that event, left alone too, ends the loop. A mouse
  down in the menu bar is tracked with `MenuSelect`; an item chosen that
  has a command ID sends `kEventCommandProcess` to the user focus, with
  the menu and the item as its source (`kHICommandFromMenu`), and the
  menu's title is then unhilited;
- `RunAppModalLoopForWindow` does the same until
  `QuitAppModalLoopForWindow` names its window;
  `BeginAppModalStateForWindow` and `EndAppModalStateForWindow` keep the
  modal windows;
- `GetLastUserEventTime` is when a mouse or keyboard event was last posted
  to the main queue, 0 before any;
- `IsMouseCoalescingEnabled` and `SetMouseCoalescingEnabled` keep the
  setting;
- `InstallEventLoopIdleTimer` (`Sources/IdleTimers32.swift`, over
  Graphite's `IdleTimer`) tells its procedure an idle period started
  once no mouse or keyboard event has been posted to the main queue for
  the delay, that it continues at each interval, and that it stopped when
  one is posted, on the loop's own thread. `RemoveEventLoopTimer` and
  `SetEventLoopTimerNextFireTime` take it as any timer.

Limits and our own choices:

- a modal window holds back only mouse downs and ups from the windows
  behind it, and the menu bar isn't disabled;
- a window made modal twice, ended when not modal, or quit with no loop
  running answers `paramErr`;
- a loop also ends when the main event loop is told to quit;
- mouse moves aren't merged, whatever the setting;
- an idle timer takes a delay of 0, and an interval of 0 or of forever
  for one that tells once; a negative or endless delay answers
  `paramErr`;
- a menu item chosen from the menu bar that has no command ID sends
  nothing.

### Standard window handler

`Sources/StandardWindowHandler32.swift` exports
`InstallStandardEventHandler` and `RemoveStandardEventHandler`, and sets
where events go, over `sendThroughChain`, `WindowClick` and
`StandardHandlers` in the private module:

- an event a control's handlers leave goes to its window's target, and
  one a window's leave to the application's. `SendEventToEventTarget`
  follows this chain; the user focus target passes to the window with the
  user focus;
- the dispatcher sends a mouse event to the window under it, with that
  window as `kEventParamWindowRef`, and a keyboard event to the user
  focus;
- a window has the standard handler after `InstallStandardEventHandler`
  on its target, or while it has `kWindowStandardHandlerAttribute`. It
  answers after every handler of the window's, and before the
  application's;
- with it, a mouse down in a window that isn't active selects the window
  and goes no further. In the active one it becomes the event of its
  part: `kEventWindowClickDragRgn` (`DragWindow`), `ClickResizeRgn`
  (`ResizeWindow`), `ClickCloseRgn` (`TrackGoAway`, then
  `kEventWindowClose`), `ClickZoomRgn` (`TrackBox`, then
  `kEventWindowZoom`), `ClickCollapseRgn` (`TrackBox`, then
  `kEventWindowCollapse` or `kEventWindowExpand`) and `ClickContentRgn`;
- a content click on a control sends the control `kEventControlClick`,
  which the handler answers with `HandleControlClick`; anywhere else it
  sends `kEventWindowHandleContentClick`, which it ignores, so the mouse
  down goes on to the application;
- whether or not a window has the handler, `kEventWindowClose` nobody
  takes disposes of the window, `kEventWindowZoom` zooms it with
  `ZoomWindowIdeal` and sends `kEventWindowZoomed`, and
  `kEventWindowCollapse` and `kEventWindowExpand` collapse and expand it
  and send `kEventWindowCollapsed` and `kEventWindowExpanded`;
- `TrackControl` and `HandleControlClick` send the control
  `kEventControlHit` for the part hit. If nothing takes it and the
  control has a command ID, they send it `kEventCommandProcess` with the
  control as the command's source (`kHICommandFromControl`).

Limits and our own choices:

- a handler that calls `CallNextEventHandler` gets "not handled" where
  the standard handler would answer; the standard response comes after
  the handler returns;
- an embedded control's events go straight to its window, not through
  the controls it is in;
- no contextual menu clicks, proxy icons, toolbar buttons or
  `kEventWindowGetClickActivation`; no close-all or zoom-all with Option;
- `InstallStandardEventHandler` on the application target installs the
  standard application handler, which stays; on any other target that
  isn't a window's it answers `paramErr`;
- installing twice, or removing a handler that isn't there, answers
  `noErr`.

### Mouse tracking regions

`Sources/MouseTrackingRegions32.swift` exports the 13 mouse tracking
region functions over `MouseTrackingRegistry` in the private module and
GraphiteWindows' `MouseTrackingRegionList`:

- `CreateMouseTrackingRegion` makes a region of a window in the window's
  coordinates, clipped to its content, or in the screen's
  (`kMouseTrackingOptionsGlobalClip`), clipped to its structure, with an
  optional clip, an ID and the program's value. A `MouseTrackingRef` is
  checked against the regions that exist, so a stale one answers
  `paramErr`;
- at each mouse event the dispatcher gets, a region the mouse left is
  sent `kEventMouseExited` and one it came into `kEventMouseEntered`,
  exits first, at the target given or the window's, from where the event
  goes on to the application. The event has the region as
  `kEventParamMouseTrackingRef` and as its direct object, the mouse's
  location and modifiers, and the window;
- the mouse is in a region only while the region's window is the one
  under it, and visible;
- `RetainMouseTrackingRegion` and `ReleaseMouseTrackingRegion` count
  owners, and the last release disposes of the region; so does disposing
  of its window;
- `ChangeMouseTrackingRegion`, `ClipMouseTrackingRegion`,
  `MoveMouseTrackingRegion` and `SetMouseTrackingRegionEnabled` change
  one region; `ClipWindowMouseTrackingRegions`,
  `MoveWindowMouseTrackingRegions`,
  `SetWindowMouseTrackingRegionsEnabled` and
  `ReleaseWindowMouseTrackingRegions` every region of a signature in a
  window;
- `GetMouseTrackingRegionID` and `GetMouseTrackingRegionRefCon` read what
  the region was made with.

Limits and our own choices:

- crossings are looked for only when a mouse event reaches the
  dispatcher, not when a region or a window changes under a still mouse;
- a disabled region forgets the mouse: enabled again with the mouse
  inside, it sends an entry at the next mouse event, and disabling sends
  no exit;
- `ChangeMouseTrackingRegion` and `MoveMouseTrackingRegion` keep the clip
  when given NULL for it; the two window-wide calls that take a clip set
  the standard clipping for NULL;
- two regions of a window may share an ID;
- options other than the two kinds answer `paramErr`.

### List Manager

A ListHandle is a Memory Manager handle to a `ListRec`, which programs
read and write; the calls read its view, cell size and scroll position
back from it each time. GraphiteLists keeps the cells' bytes and which are
selected, works out which cells show and where, and decides what a click
and its drag select from the modifiers and the record's selection flags.

- making and disposing: `LNew` and `CreateCustomList`, with a vertical,
  a horizontal or both scroll bars, placed just outside the view;
- rows and columns: `LAddRow`, `LAddColumn`, `LDelRow`, `LDelColumn`;
- cells: `LSetCell`, `LAddToCell`, `LClrCell`, `LGetCell`,
  `LGetCellDataLocation` (the cells handle holds every cell's bytes);
- walking, searching and selecting: `LNextCell`, `LGetSelect`,
  `LSetSelect`, `LSearch` (the standard comparison folds a to z to
  capitals);
- showing: `LRect`, `LDraw`, `LUpdate`, `LSetDrawingMode`, `LActivate`,
  `LScroll`, `LAutoScroll`, `LSize`, `LCellSize`;
- clicks: `LClick` follows the button, calls the click-loop procedure,
  scrolls when the drag leaves the view, and tracks the scroll bars;
  `LLastClick`;
- the record's accessors, and the UPP calls.

The standard definition draws a cell's bytes as text in the port's font,
inverted when selected. A program's definition is sent the init, draw and
close messages. `LNew`'s procedure ID names a definition set with
`RegisterListDefinition`; an 'LDEF' resource's 68K code can't run here, so
a list with any other ID draws as the standard one does. A list with one
scroll bar that is to leave room for a size box stops the bar short of it.

Not yet written: the standard icon definition, and the hilite message.

### TextEdit

A TEHandle is a Memory Manager handle to a `TERec`, its text in the
`hText` handle; programs read and write both, so each call reads the text,
length and selection from the record and writes them back, with the line
starts, after. GraphiteText's `TextEditLayout` breaks the lines (at
returns, and before a word that would pass the destination's width,
unless `crOnly` is negative) and places and hit-tests the characters;
`TextEditBuffer` and `TextEditClick` decide what typing, Backspace, the
arrows and clicks do.

- records: `TENew` (in the current port's font, face and size, the
  font's height a line), `TEDispose`;
- text: `TESetText`, `TEGetText`, `TECalText`, `TEInsert`, `TEDelete`,
  `TESetSelect`, `TEKey`;
- the private scrap: `TECut`, `TECopy`, `TEPaste`, `TEScrapHandle`,
  `TEGetScrapHandle`, `TESetScrapHandle`, `TEGetScrapLength`,
  `TESetScrapLength`, and the clipboard: `TEToScrap` puts the private
  scrap on it as `'TEXT'`, `TEFromScrap` copies its `'TEXT'` back
  (`teScrapSizeErr` past 32,767 bytes);
- clicks and activity: `TEClick` (a double click selects by words, Shift
  extends), `TEActivate`, `TEDeactivate`, `TEIdle` (the caret blinks at the
  caret time), `TEUpdate`, `TETextBox`;
- scrolling: `TEScroll`, `TEPinScroll`, `TESelView`, `TEAutoView`,
  `TEFeatureFlag`, `TESetAlignment`;
- places: `TEGetOffset`, `TEGetPoint`, `TEGetHeight`, `TEGetHiliteRgn`;
- hooks: `TESetClickLoop` (called during `TEClick`), `TECustomHook` and
  the do-text, find-word and recalc hooks, which are kept but not called.

Text is drawn with QuickDraw in the record's port; an active record's
selection is inverted, and its insertion point shows a caret.

Styled records (`TEStyleNew`) keep their runs in GraphiteText's
`TextEditStyleRuns`. The runs move with the text as it changes:

- new text takes the null style if one was set, or else the style
  before it;
- each byte is measured in its run's font;
- each line is as high as its highest run, unless the program gives
  `lineHeight` a fixed value.

After every change the runs are written out to the record's
`TEStyleRec`: the run table with its closing entry at the length plus
1, the style table with counts, heights and ascents, the line height
table, and the null style's scrap. As documented, `txSize` is -1 and
`txFont` and `txFace` hold the style record's handle.

- styles: `TESetStyle` (an insertion point sets the null style;
  `doToggle` takes off a face that the whole selection has; `addSize`
  stays between 1 and 255), `TEReplaceStyle`, `TEGetStyle`,
  `TEContinuousStyle`, `TENumStyles`;
- style records and scraps: `TEGetStyleHandle`, `TESetStyleHandle`
  (reads the given record's runs), `TEGetStyleScrapHandle`,
  `TEUseStyleScrap`, `TEStyleInsert`, and `TEStylePaste`, which pastes
  the private scrap in the styles it was cut or copied with.

Not yet written: styles on the clipboard (`'styl'`). The hook UPP calls
are there, but TextEdit itself calls only the click loop's hook.

### MLTE

A text object is GraphiteText's `TXNObject` document shown in a window or a
port. The document keeps:

- the text, in UTF-16;
- its style runs (font, face, size and color);
- the selection;
- the undo history: typing joins one step, and named action groups undo as
  one.

TextEditLayout breaks the lines over one Mac OS Roman byte per UTF-16
unit, so its offsets are the document's. Each run is measured and drawn
with QuickDraw in its own style; a character Mac OS Roman can't hold is
drawn as a question mark. Each line is as high as its highest run.

- objects: `TXNInitTextension` (its first font is new objects' starting
  style), `TXNCreateObject`, `TXNNewObject` (empty, or with a file),
  `TXNDeleteObject`, and attaching to a window or port;
- events: keys, clicks (double clicks select words, Shift extends),
  focus, idle caret blinking, updates and drawing;
- editing: cut, copy and paste through the clipboard's `'utxt'` and
  `'TEXT'`, clear, undo and redo, `TXNCanUndo`/`TXNCanRedo` by action
  key, action groups, change counts;
- data: `TXNGetData` (UTF-16), `TXNGetDataEncoded` and `TXNSetData`
  (`'utxt'` or `'TEXT'`), `TXNDataSize`, `TXNEchoMode`, `TXNFind` (case
  and whole-word options);
- styles: `TXNSetTypeAttributes` (QuickDraw font, size in points or
  Fixed, face, color; an insertion point sets what's typed next),
  `TXNGetContinuousTypeAttributes`, `TXNCountRunsInRange`,
  `TXNGetIndexedRunInfoFromRange`, `TXNSetBackground`;
- controls: read-only, word wrap, justification, line direction, font
  substitution, selection display, visibility, auto scrolling and the
  rest of the single-value tags;
- frames: view, destination and text rectangles, `TXNScroll` in pixels,
  lines or views with the scroll info procedure told after, line counts
  and metrics, offsets to and from points; `TXNGrowWindow` and
  `TXNZoomWindow` for an object that fills its window;
- files: `TXNSetDataFromCFURLRef` and `TXNReadFromCFURL` read plain text in
  Mac OS Roman and refuse rich text; `TXNSetDataFromFile` and
  `TXNNewObject` read `'TEXT'` and `'utxt'` files (a byte order mark tells
  the order, else it is the processor's), and `TXNSave` writes them at the
  open file's mark; `TXNRevert` reads the file last read or saved again;
  `TXNFlattenObjectToCFDataRef` gives `'utxt'` or `'TEXT'`;
- drops: `TXNDragTracker` and `TXNDragReceiver` take a drag's text. The
  object starts no drags and installs no handlers of its own;
- text boxes: `TXNDrawUnicodeTextBox` and `TXNDrawCFStringTextBox` in the
  port's font, also when a style is given, as nothing here reads an
  `ATSUStyle`. Flushness works; lines aren't justified, and turned or
  vertical text and a `CGContext` answer `kTXNDisabledFunctionalityErr`.

`TXNCanUndoAction`, `TXNCanRedoAction` and the counts by action know the
names a program gives its groups. MLTE's own action names, document types and
option keys are exported strings whose values aren't known yet: they are
NULL, so a step in no group has no name, and `TXNReadFromCFURL` refuses any
options. The action name mapper and contextual menu setup procedures are
kept but not called.

A plain text file's styles are a style scrap in a `'styl'` resource, as
Inside Macintosh describes for TextEdit's documents. The first one a file has
is read. No source we use tells which number MLTE gives its own, so
`TXNSave` writes 128, the first number not kept for the system. MLTE's native
`'txtn'` form and rich text are refused with `kTXNDataTypeNotAllowedErr`
before anything is written, and styles asked for as `'MPSR'`, whose form isn't
documented, are left out of the file.

`TXNVersionInformation` answers 1.3, a final release, as a `NumVersion`'s
four bytes, with both feature bits set: text is Unicode and input comes
through Carbon events. The number is our own choice, as no source we use
gives MLTE's: 1.3 is the latest version the interface names any call for.

Not yet written:

- `TXNWriteRangeToCFURL`, whose options are keyed by the strings that have no
  value yet, and whose form without options is MLTE's native one;
- tabs, margins and font menus;
- printing.

### Text Services Manager

`NewTSMDocument` makes a document that HIToolboxPrivate's
`TextServicesDocuments` keeps by identifier, so a deleted or unknown
identifier is `tsmInvalidDocIDErr`, never a pointer that is followed.

- documents: `NewTSMDocument`, `DeleteTSMDocument`,
  `ActivateTSMDocument` (at most one is active), `DeactivateTSMDocument`,
  `FixTSMDocument`, `UseInputWindow`, `TSMSetInlineInputRegion`;
- `TSMGetActiveDocument` and the document property calls work on these
  documents; the reference constant reads back as the `refc` property;
- there are no text service components (no input methods):
  - `GetServiceList` gives an empty list;
  - `GetDefaultInputMethod` reports `tsmDefaultIsNotInputMethodErr`,
    the input source being a keyboard layout;
  - opening, selecting or setting one fails with the documented error;
  - a call to a component instance returns `badComponentInstance`;
- `GetTextServiceLanguage` and `SetTextServiceLanguage` keep a Roman
  script and language.

`NewTSMDocument` returns `noErr` and not `tsmScriptHasNoIMErr`, which is
a guess: the reference allows either when no input method is opened, and
what Mac OS X returns for a Roman keyboard hasn't been observed.

`SendTextInputEvent` sends an event to the user's focus. When no handler takes
text, it becomes the original Event Manager's key events, one for each Mac Roman
character, without the Apple events Mac OS X tries first. A dialog keeps the
document and record the `TSMTE.h` calls give it, and nothing is done with them.

Not yet written: `KeyScript`.

### Keyboard layouts

`Sources/KeyboardLayouts32.swift` exports the Keyboard Layout API and
`KeyTranslate` over `KeyboardLayoutCatalog` in the private module and
GraphiteEvents' `KeyboardLayout`. There is one layout, the U.S. one, which
is the layout key events are typed with:

- `KLGetKeyboardLayoutCount` answers 1, and
  `KLGetKeyboardLayoutAtIndex`, `KLGetKeyboardLayoutWithIdentifier`
  (`kKLUSKeyboard`), `KLGetKeyboardLayoutWithName` ("U.S.", compared
  exactly) and `KLGetCurrentKeyboardLayout` give the same reference;
  `KLSetCurrentKeyboardLayout` takes it and changes nothing;
- `KLGetKeyboardLayoutProperty` gives the identifier, the group (the Roman
  script), the language and the kind as numbers in the pointer's place,
  the name and the localized name as one string the layout keeps, and
  the Unicode layout data as a pointer to the layout's `'uchr'` bytes;
- `KeyTranslate` answers the MacRoman character a virtual key types with
  the shift and caps lock of the key code's high byte, 0 for a key with
  none. It doesn't read the resource it is given.

Limits and our own choices:

- the layout has no `'KCHR'` resource: its kind is `kKLuchrKind` and its
  `kKLKCHRData` is NULL, as its icon is. `KeyTranslate` works with NULL;
- there are no option characters and no dead keys, so `KeyTranslate`
  leaves the state alone and never answers a second character;
- an index, identifier, name or reference no layout has, and an unknown
  property tag, answer `paramErr`, which the reference doesn't name.

### Type selection

`TypeSelectClear`, `TypeSelectNewKey`, `TypeSelectCompare` and
`TypeSelectFindItem`, over GraphiteCore's `TypeSelection`. The program's
`TypeSelectRecord` is the whole state. The 2009 reference names the calls and
says little of what they do, so these rules are ours, after the Unicode type
selection in CarbonCore: a key-down or repeated key with no Command adds its
character, and the keys start over after a second without one; comparing
ignores case and accents; the item found is the first in sorted order that
begins with the keys, else the one that sorts next, and the other two modes
give the item sorted just before or just after the keys. Items are counted
from 0, and -1 is the answer when there is nothing to find. None of this was
checked on a Mac.

### Drag Manager

A drag's items, flavors and state are GraphiteEvents' `Drag`, and
`DragTracker` works out the messages tracking handlers get. 39 calls:

- `NewDrag`, `DisposeDrag`; a `DragRef` is kept by number, so a disposed
  one is `badDragRefErr`;
- items and flavors: `AddDragItemFlavor` (a null data pointer is a
  promise), `SetDragItemFlavorData`, the count, index, flags, size and
  data calls, and item bounds, which follow the pinned mouse;
- promised data is asked of the `SetDragSendProc` procedure the first
  time its size or data is read;
- `TrackDrag` follows the mouse until the button comes up. The tracking
  handlers of the window under it, then the application's, get the
  enter, in and leave messages, and the drop goes to that window's
  receive handlers with the port set to the window;
- the mouse, origin, modifiers, attributes, allowable actions, drop
  action and behaviors of a drag; `SetDragInputProc`; `WaitMouseMoved`.

Drags stay inside the application: a drop outside its windows, or on a
window with no receive handler, is `dragNotAcceptedErr`.

Nothing is drawn: no outline or image follows the mouse
(`SetDragImage`, `SetDragImageWithCGImage` and `SetDragDrawingProc` are
accepted and unused), and `ShowDragHilite` and its relatives only keep
whether highlighting is on.

Two guesses the reference doesn't settle:

- the leave messages are sent after the receive handlers, not before;
- a new drag allows every action (`kDragActionAll`) until
  `SetDragAllowableActions` says otherwise.

`GetDragHiliteColor` answers the theme's drag highlight brush
(`kThemeBrushDragHilite`) for any window.

`ZoomRects` and `ZoomRegion` draw no outline.

`SetDropLocation` keeps a copy of the receiver's descriptor of where the drop
landed, made by the Apple Event Manager (`libAE.so`, which the library
links), and `GetDropLocation` gives a copy of it, a null descriptor until one
is set.

A drag holds a pasteboard of HIServices' Pasteboard Manager:
`NewDragWithPasteboard` keeps the sender's until the drag is disposed of, and
`GetDragPasteboard` gives it, or for a drag made with `NewDrag` a pasteboard
of the drag's own, made the first time. From then on the pasteboard's items
are the drag's and the drag's the pasteboard's, item for item, through
Graphite's `PasteboardMirror`: for the flavor types that Apple's list of
system-declared identifiers gives an identifier, with the same flags, a
promise being kept by the side that made it. Other types stay on the side
that added them, and clearing the pasteboard empties the drag. A pasteboard
that is joined to something already, as the clipboard is to the scrap, is
only held. These rules are ours: the Drag Manager's header says only that
such a drag contains the pasteboard.

### Scrap Manager

Each `ScrapRef` names one of GraphiteScrap's scraps, held by the
process's registry by name; `GetCurrentScrap` is the clipboard's
(`com.apple.scrap.clipboard`). A flavor is a type, flags and bytes, or a
promise of bytes (no data, a size or `kScrapFlavorSizeUnknown`) that the
scrap's promise keeper is asked to keep when its bytes, or its unknown
size, are first wanted. The clipboard's scrap and the find scrap are one with
HIServices' clipboard and find pasteboards: what is put or cleared through
either shows through the other, for the types that have a uniform type
identifier, and a promise is kept by the side that made it. Text that a
pasteboard's owner puts is the scrap's in the other plain text flavors as
well (`'TEXT'`, `'utxt'`, `'utf8'`, `'ut16'`), flagged as translated.

- scraps: `LoadScrap` and `UnloadScrap` (nothing to do), `GetCurrentScrap`,
  `GetScrapByName` (`kScrapClearNamedScrap` empties it), `ClearScrap`,
  `ClearCurrentScrap`;
- flavors: `PutScrapFlavor` (with the documented checks of type, flags and
  size, and of a kept promise's flags and size), `GetScrapFlavorFlags`,
  `GetScrapFlavorSize`, `GetScrapFlavorData` (the count comes back as the
  flavor's size), `GetScrapFlavorCount`, `GetScrapFlavorInfoList`;
- promises: `SetScrapPromiseKeeper`, `CallInScrapPromises` and the
  keeper's UPP calls.

Scraps live in the process: nothing is shared with other programs yet.
`TranslateScrap` is not written.

### Help Manager

Help tags are kept and read back; none is drawn, and nothing shows one
when the mouse rests. `HelpTags.swift` in the private module has the
record's layout and the settings.

- content: `HMSetControlHelpContent`, `HMGetControlHelpContent`,
  `HMSetWindowHelpContent`, `HMGetWindowHelpContent`,
  `HMSetMenuItemHelpContent` and `HMGetMenuItemHelpContent`, where item 0
  is the menu's title. A Core Foundation string a record names is
  retained while the record is kept;
- content procedures: the four `HMInstall…ContentCallback` calls and the
  four `HMGet…ContentCallback` calls. The procedures are never called;
- settings: `HMAreHelpTagsDisplayed`, `HMSetHelpTagsDisplayed`,
  `HMSetTagDelay`, `HMGetTagDelay`;
- `HMDisplayTag`, `HMHideTag`, `HMHideTagWithOptions`: the tag is taken as
  up or down, and that is all.

Guesses: reading the tag of something that was given none answers a record
with no content; the tag delay is 0 until it is set; an item past the
menu's last is a parameter error. The strings a tag names stay retained
when the control, window or menu that has the tag goes.

`HMGetHelpMenu` puts an empty Help menu last in the menu bar the first time it
is called.

Not yet written: `HMSetMenuHelpFromBalloonRsrc` and
`HMSetDialogHelpFromBalloonRsrc`, which read resource formats not
described in the sources used here.

### Translation Manager

There are no translation extensions, so an application opens a document as
it is or not at all:

- `CanDocBeOpened` answers `domNative` for a document whose type is in the
  list of native types it is given, `domWildcard` where the list has
  `'****'`, and `noTranslationPathErr` with `domCannot` otherwise.
  `HIToolboxPrivate`'s `DocumentOpenMethod` makes the choice.
- `GetFileTranslationPaths` answers 0 paths and `ExtendFileTypeList` 0 more
  types. `GetPathFromTranslationDialog` and `TranslateScrap` answer
  `noTranslationPathErr`, and no dialog is shown.
- `TranslateFile` and `GetTranslationExtensionName` answer
  `badTranslationSpecErr` for every path, none being this system's.

- `GetFileTypesThatAppCanNativelyOpen` gives the types of an application's
  `'open'` resource, up to 64 with a zero after fewer, and
  `GetDocumentKindString` the string a creator's `'kind'` resource lists for
  a type, or the application's name there with " document" after it.
  Graphite's `OpenResource` and `KindResource` read the two resources.
  `CanDocBeOpened` with no list of types goes by the `'open'` resource too.

Our own choices, where the reference says only "a result code": which of
its result codes each of these answers, `afpItemNotFound` among them for an
application with no such resource; that a type listed by name counts as
native even beside the wildcard; that the two resources are looked for only
in the resource files the program has open, the first with the signature
being taken, there being no desktop database to find another application
by; and that only a `'kind'` resource of region 0 is used.

The two calls for translation extensions, which the reference says Carbon
does not support, answer `unimpErr`.

### Interface Builder Services

`Sources/Nibs32.swift` opens a bundle's nib by its `objects.xib` and makes its
windows, menus and menu bars; HIToolboxPrivate's `NibDocument` reads the XML
and `NibObjects` what it describes. What to know:

- a nib without an `objects.xib` isn't found: other kinds aren't read;
- every window has the standard handler, whatever the nib says of it, as the
  nib's own switch for that isn't known;
- the controls are push, bevel and round buttons, static and edit text, pop-up
  buttons, checkboxes, radio groups and group boxes. A control of another
  class is a user pane at its bounds, with its ID, command and subviews;
- a pop-up button's title isn't drawn, and bevel buttons and images have no
  picture;
- help tags, the theme brush and the window's other options aren't read;
- the menu a nib names `_NSAppleMenu` is the application menu, and ends with
  a separator and Quit with the application's name (`CFBundleName`), the Quit
  command and Q for its key, as items of the menu like its others. The
  system's other items there (Services, Hide, Preferences) aren't added.

### Universal procedure pointers

`Sources/UPP32.c` has the `New…UPP`, `Dispose…UPP` and `Invoke…UPP` calls
of 82 kinds of procedure, 246 functions, in C: each invocation's argument
list is the procedure's own. A UPP is the procedure's address, as the
headers' own inline forms have it: making one gives the procedure back,
disposing of one does nothing, and invoking one calls it.

It is written by a script from the declarations and kept as source. The
22 kinds the SDK no longer declares stay placeholders until their
signatures are known. Having a UPP call does not mean the library calls
the procedure: that is each manager's matter.

### Groups

The 32-bit placeholders by area, for the agents that write them. Each
group moves its declarations from `HIToolboxDeclared32.h` into the header
they belong to (inside `#if !__LP64__`, with comments), writes the bodies,
and regenerates.

| Group | Headers | Placeholders |
|---|---|---|
| Windows | MacWindows, HIWindowViews, HIToolbar | about 87 (see [Window Manager](#window-manager)) |
| Menus | Menus, HIMenuView | about 23 (see [Menu Manager](#menu-manager)) |
| Controls and views | Controls, ControlDefinitions, HIView and the HI*View headers, HIComboBox, HISearchField | about 197 (see [Control Manager](#control-manager)) |
| Data browser and lists | HIDataBrowser, Lists | about 180 (see [List Manager](#list-manager)) |
| Text | MacTextEditor, TextEdit, TextServices, TSMTE | about 133 (see [TextEdit](#textedit), [MLTE](#mlte) and [Text Services Manager](#text-services-manager)) |
| Dialogs and help | Dialogs, MacHelp, Notification, Translation, TranslationExtensions, TypeSelect | about 62 (see [Dialog Manager](#dialog-manager) and [Help Manager](#help-manager)) |
| Appearance | Appearance | about 29 (see [Appearance Manager](#appearance-manager)) |
| Events, scrap and drag | Events, CarbonEvents, CarbonEventsCore, Scrap, Drag, AEInteraction, Keyboards, MacApplication, HIArchive, HIAccessibility, HIToolboxDebugging, IBCarbonRuntime | about 197 (see [Original Event Manager](#original-event-manager), [Scrap Manager](#scrap-manager) and [Drag Manager](#drag-manager)) |
| Undeclared | no header of the current SDK | 720 |

The undeclared exports are mostly undocumented; each goes to the group whose
area it names once its declaration is established from documentation.
