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
none left there. On Linux, the nine HITheme functions that answer a shape or
measure text return `unimpErr`, until HIShape and Core Text are available
there (see [HITheme metrics and shapes](#hitheme-metrics-and-shapes)).

Windows, dialogs, menus, controls and the other parts of the 32-bit Toolbox
are not in today's 64-bit HIToolbox, so nothing here exports them.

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
objects (windows, menus, views) are to be built on the same model.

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
- On Linux there is no HIShape or Core Text yet: `HIThemeGetButtonShape`,
  `HIThemeGetMenuBackgroundShape`, the tab and tab pane shapes,
  `HIThemeGetTrackThumbShape`, `HIThemeGetWindowShape` and
  `HIThemeGetTextDimensions` return `unimpErr` there. Every rectangle,
  position, value and hit test works on Linux.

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
- Apple events: the interaction level, `AEGetTheCurrentEvent`,
  `AESetTheCurrentEvent`, `AESuspendTheCurrentEvent` and
  `AEResumeTheCurrentEvent` are tracked here. On macOS, `AESend` handles an
  event addressed to the process itself at once, through the handlers
  installed with the Apple Event Manager, and passes any other to
  `AESendMessage`; the idle and filter procedures are not called.
  `AEInteractWithUser` always returns `errAENoUserInteraction`, since there
  is no desktop to bring the application forward on. `AEResetTimer` cannot
  reach a sender's timer (`procNotFound`). `AEProcessAppleEvent` finds no
  high-level event waiting (`noOutstandingHLE`) and `AEProcessEvent` no
  Apple event in the Carbon events made here, since Apple events arrive
  through the Apple Event Manager's own run-loop source. On Linux there is no
  Apple Event Manager: `AESend` reports no handler (`errAEEventNotHandled`).
