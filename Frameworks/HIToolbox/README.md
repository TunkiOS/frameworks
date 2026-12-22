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
continuations, and secure-input nesting state. It also exposes the public Text Input Sources
functions and property keys for Graphite’s U.S. keyboard layout, including a
Unicode layout resource accepted by SDK UCKeyTranslate. The C
interfaces use the 64-bit SDK's OSType, ByteCount and ItemCount layouts.
GraphiteEvents supplies the event values, reference identity, queue ownership
and secure-input state. HIToolboxPrivate supplies the portable thread loop
and coercion integration.

The text input source is a retained Core Foundation runtime object with its
own registered type ID. Its properties come from Graphite’s keyboard layout.
Additional installed layouts, input methods and desktop selection changes
remain pending.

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
  `Headers.m` (the text input source class and its keys) and
  `TextInputSources.swift` are built on Apple platforms only.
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

Every documented function outside the event core and text input sources
is still a placeholder: Apple event interaction, keyboard and text services
(Keyboards, TextServices, TSMTE, IMK), windows, dialogs, notifications and
help (MacWindows, Dialogs, Notification, MacHelp, HIWindowViews), menus
(Menus, HIMenuView), HIObject, HIView and controls (HIObject, HIView,
Controls, ControlDefinitions, HIButtonViews, HIComboBox, HIContainerViews,
HIDataBrowser, HIToolbar, and the other HI*View headers), and HITheme and the
Appearance Manager. Of the event core, `AcquireFirstMatchingEventInQueue`,
`Button`, `CheckEventQueueForUserCancel`, `CopyEventCGEvent`,
`CopySymbolicHotKeys` and a few others are also still placeholders; see
`Sources/Placeholders.c` for the current list.
