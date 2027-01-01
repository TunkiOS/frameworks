# SwiftUI

SwiftUI.framework, built from a vendored copy of
[OpenSwiftUI](https://github.com/OpenSwiftUIProject/OpenSwiftUI) (MIT, see
`LICENSE`) with library evolution and SwiftUI's own module and ABI names, so
apps built against the SDK's SwiftUI bind to it by the same Swift symbols.

This folder holds the `SwiftUI` module (`Sources/SwiftUI`), its C and
Objective-C helpers (`Sources/CSwiftUI`), and `Sources/ScrollPhysics`, a
link to AppKitPrivate's `ScrollPhysics.swift`: finger scrolling's velocity,
coasting and rubber band, which UIKit-hosted scroll views share with
AppKit's touch scrolling. It is built as a module of the package's own and
imported internally, so it adds nothing to SwiftUI's interface.

The rest of the stack is in the frameworks under it, each in its own
folder and with a symbolic link in `Sources/`, so one package
(`Package.swift`) builds them together. They make a library of their own,
SwiftUICore.framework, which SwiftUI re-exports:

- `Frameworks/SwiftUICore`: the `SwiftUICore` module, its C helpers
  (`SwiftUI_SPI`) and its macros (`SwiftUIMacros`);
- `Frameworks/AttributeGraph`: the attribute graph;
- `Frameworks/RenderBox`: paths, colors and display lists.

The headers in `include/` are the SDK's public C and Objective-C interface,
and `Sources/Placeholders.m` its placeholders, as for every scaffolded
framework; the Swift build doesn't use them.

## Building

On a Mac with Xcode:

```sh
OVERLAY_TARGET=arm64-apple-macos15.0 Scripts/build-swiftui.sh <runtime directory>
```

builds every module for the target and links two libraries, each with the
SDK's install name: `<runtime directory>/SwiftUICore.framework/SwiftUICore`,
with the core module, the attribute graph and the renderer, and
`<runtime directory>/SwiftUI.framework/SwiftUI`, with this folder's code.
SwiftUI re-exports SwiftUICore, CoreTransferable, DeveloperToolsSupport and,
on iOS and Mac Catalyst, UIKit, as the SDK's does, so a program finds every
symbol under SwiftUI's name, whichever library has it. A process needs both.
The default target is `arm64-apple-ios18.0`. Others are
`x86_64-apple-macos15.0`, and `x86_64-apple-ios18.0-macabi` or
`arm64-apple-ios18.0-macabi` for Mac Catalyst.

| App | Architectures | Backend |
| --- | --- | --- |
| macOS | arm64 and x86_64 | AppKit hosting (`NSHostingView`, `NSHostingController`) |
| iOS | arm64 | UIKit |
| Mac Catalyst | arm64 and x86_64 | UIKit |

The build compiles against changed copies of what the SDK has, kept under
`.build`:

- AppKit's interface, without `import SwiftUICore`, which would bring in the
  SDK's SwiftUI types next to these;
- UIKit's module, made from the SDK's interface over the SwiftUICore just
  built, for the same reason: UIKit's `UITraitBridgedEnvironmentKey` refines
  this `EnvironmentKey`. SwiftUICore is therefore built first;
- UIKit's stub, without the entries that send a program built for a system
  before 26.0 to SwiftUI for that protocol: this is SwiftUI, which binds it to
  UIKit;
- Observation's, declaring the SPI SwiftUI tracks views' reads with
  (`ObservationTracking._AccessList`, `_installTracking`, `init(_:)`,
  `changed`), which `libswiftObservation` exports but the interface leaves
  out. Observation is Swift's own, so views track the `@Observable` types of
  apps built against the SDK.

`Scripts/test-swiftuicore.sh <runtime directory>` checks the two libraries:
their names, that SwiftUICore links nothing over it, that nothing is defined
twice, that `UITraitBridgedEnvironmentKey` is left to UIKit, and a program
linked to SwiftUICore alone, which runs on a Mac's targets. There it also runs
`Tests/HostedView.swift`, a program built against the SDK that hosts a view in
an `NSHostingView` or a `UIHostingController`, with the system's SwiftUI and
then with this one, and on Mac Catalyst `Tests/BridgedTrait.swift`, whose
environment key is bridged to a trait.

### Running on a Mac

A program run on a Mac with the runtime directory itself in
`DYLD_FRAMEWORK_PATH` stops as soon as it hosts a view. The variable applies
to the system's libraries too, so the system's AppKit, which is linked to
SwiftUICore, gets this one, without names it binds: on macOS 27.0, 6965 of
the 22089 places where the system's libraries refer to SwiftUICore are then
left without a symbol, and AppKit calls one of them when it sets up an
appearance. The same happens on Mac Catalyst. This repository's UIKit binds
one name of SwiftUICore's, which this one has, and
`Scripts/test-uikit-swiftuicore.sh` runs a plain UIKit program over both. A
program that hosts a view hasn't been run that way.

```sh
Scripts/stage-swiftui-for-mac.sh <runtime directory> <other directory>
DYLD_FRAMEWORK_PATH=<other directory> <program>
```

writes copies in which SwiftUICore has a name of its own, which only this
SwiftUI and the frameworks over it load, and the system's kits keep the
system's. The program above measures and lays out its view then, on macOS and
on Mac Catalyst. Programs that make a control of the system's AppKit, an
`NSButton` say, still stop: the system's SwiftUICore loads SwiftUI by its
install name to ask it for a class, gets this one, and the class is not of
the type it expects. That was so when SwiftUI was one library.

It compiles and links against this repository's DeveloperToolsSupport
(`Frameworks/DeveloperToolsSupport`), whose resources' names and bundles
SwiftUI reads through its `Resources` SPI, building it first when needed.

SwiftUI's own extensions on SwiftUICore's types mangle as extension members,
while apps bind them as the types' members, since in the SDK those types
are originally SwiftUI's. The build gives each such member the name apps
bind as an alias, where both demangle to the same declaration and neither
library has the name already.

Which library a symbol is in follows the module that declares it, and that
is not always where the SDK has it. Debug builds compared with the 27.3
SDKs' stubs:

| | iOS arm64 | Mac Catalyst arm64 | macOS arm64 |
|---|---|---|---|
| SwiftUICore's here and in the SDK | 24891 | 24869 | 25047 |
| SwiftUI's here and in the SDK | 7093 | 7134 | 5149 |
| SwiftUI's here, SwiftUICore's in the SDK | 1719 | 1738 | 1235 |
| SwiftUICore's here, SwiftUI's in the SDK | 116 | 116 | 116 |

The third row is what this repository added to the SwiftUI module rather than
to SwiftUICore, much of it in `Sources/SwiftUI/Compat`: platform items, touch
events, visual effects, `ImageRenderer`, `Canvas`, device hinges and others.
The last is `AppStorage`, `SceneStorage` and `SequenceGesture`. An app is not
affected: SwiftUICore's stub lets only the system's own frameworks link it, so
the linker binds an app's symbols to SwiftUI, which has its own and
re-exports the rest. A framework of the system's that binds one of the third
row's to SwiftUICore would not find it, nor the names that are in neither
library here (see "Running on a Mac").

`UITraitBridgedEnvironmentKey` is a type alias to UIKit's protocol
(`Sources/SwiftUI/Data/Environment/Environment+UITraitKey.swift`), as in the
SDK, and UIKit has the protocol's seven symbols. A program built for a system
before 26.0 looks for them in SwiftUI, which finds them in the UIKit it
re-exports; one built for 26.0 or later looks in UIKit. `EnvironmentValues`'
subscript by such a key is public, with the SDK's symbols. This SwiftUI needs
a UIKit that has the protocol: this repository's, or the system's from 26.0
on.

## Sources

The sources are OpenSwiftUI at
[`fe566a7`](https://github.com/OpenSwiftUIProject/OpenSwiftUI/commit/fe566a7bd98a17b86c7883f63719a9d8639503f3),
with these changes:

- **Names.** The `Open` prefix is gone everywhere: modules
  (`OpenSwiftUI` → `SwiftUI`, `OpenSwiftUICore` → `SwiftUICore`,
  `COpenSwiftUI` → `CSwiftUI`), compilation conditions (`OPENSWIFTUI_` →
  `SWIFTUI_`), SPI groups (`ForSwiftUIOnly`), symbols named in C
  (`$s7SwiftUI…`), and the frameworks under it (`AttributeGraph`,
  `RenderBox`).
- **One configuration.** The build options OpenSwiftUI reads from the
  environment are fixed to this build's: SwiftUI's ABI names, Compute as
  the attribute graph, no Apple private frameworks (CoreUI, RenderBox,
  Gestures and the like), no SwiftUI renderer interposing, and Darwin only.
  The code for the other choices is removed, and so are files left empty
  by it, the tests, the documentation catalog, OpenCoreGraphics (SwiftUI
  uses CoreGraphics and QuartzCore), OpenObservation and the
  DarwinPrivateFrameworks and SymbolLocator packages.
- **ABI.** Protocol descriptors and interposed symbols take SwiftUI's ABI
  name; `SceneBuilder` is a struct; `WindowGroup` has
  `init(id:title:lazyContent:)`, which SwiftUI's inlinable initializers call.
  `ForEach.init(_:idGenerator:content:)` and `ForEach.IDGenerator` are public,
  where they were the package's: the SDK's stub of SwiftUICore exports their
  symbols, and a framework that holds content of its own in a `ForEach`
  (`_MapKit_SwiftUI`) is then built against SwiftUI's interface alone.
- **Two libraries.** What lets SwiftUICore be a library under UIKit and
  AppKit: `SwiftUI_SPI/Util/CoreGlue.m` loads SwiftUI by its install name
  rather than searching what is loaded; and `NSTextEncapsulation` is a
  protocol instead of a class, whose class and attribute name
  `SwiftUI_SPI/Shims/UIFoundation/NSTextEncapsulation.m` looks up by name at
  run time, so `Text.Encapsulation.resolve(in:)` can return nil.
- **UIKit's protocol.** `UITraitBridgedEnvironmentKey` was declared in
  `Environment+UITraitKey.swift`, and is an alias of UIKit's there. The
  subscript of `EnvironmentValues` that takes such a key is public.
- **Hover text on Mac Catalyst.** The setting is always off
  (`Sources/SwiftUI/Accessibility/AccessibilityCoreUserSettings.swift`): no
  library on a Mac exports `_AXSHoverTextEnabled`, and SwiftUI did not load
  there while it referred to it.
- **This repository's QuartzCore.** Its headers declare `CAFilter`,
  `CABackdropLayer` and the presentation modifiers, which the SDK's leave
  out. Where the QuartzCore being built against has those headers, the shims
  in `SwiftUI_SPI/Shims/QuartzCore` include them and declare no class of
  their own, and give `CAFilter` its `init(key:)` and `setInput(value:key:)`
  and `CAPresentationModifierGroup` its `init(capacity:)` in categories: a C
  function's Swift name can't make it a member of another module's class.
  Against the SDK they are as they were.
- **Decimals and signposts.** `AccessibilityValue` makes its numbers with
  `NSDecimalNumber(decimal:)`, and the signposts of `ArchiveData` and
  `CodableImage` give their values no attributes: this repository's
  Foundation does not bridge `Decimal` to `NSNumber` yet, nor does its os
  overlay take `attributes:` in a signpost's message.
- **Added files**, in `Sources/SwiftUI/Compat`: the API apps built against
  the SDK use that OpenSwiftUI lacks, or has under other names, including
  AppKit and UIKit hosting, controls, navigation, presentation, scrolling,
  text input, toolbars, Canvas and ImageRenderer (drawn without RenderBox's
  renderer). Each file's header says how complete it is.
- **Windows and scenes on macOS.** The scene list keeps a single window's
  title and content, each window's resizability, behaviors and hidden title
  bar, which `AppWindowsController` applies when it makes the window, and
  the first window shown at launch is the first scene presented at launch
  that isn't suppressed. The placeholder `PresentedWindowContent` is
  replaced by the one in `Compat/WindowActions.swift`.
- **More of `Compat` on macOS.** `LazyVGrid`, `LazyVStack` (which makes every
  row), `Canvas` (drawn by an AppKit view) and the `task` modifiers are built
  for macOS too.

`Sources/SwiftUI/Resources/mac-materials.json` and
`SwiftUICore/Sources/SwiftUI_SPI/Resources/CoreDateProvider.strings` are
OpenSwiftUI's. `SwiftUICore/Sources/SwiftUI_SPI/SwiftUITargetConditionals.h`
is under the Apache License 2.0, as its header states.

Swift Syntax is a package dependency, for the macros.

## Checking

Compare the exported Swift symbols with an app's imports to find what is
still missing:

```sh
dyld_info -imports App.app/App | grep -o '_$s7SwiftUI[^ ]*' | sort -u \
  | comm -23 - <(nm -gU SwiftUI.framework/SwiftUI SwiftUICore.framework/SwiftUICore | awk '{print $3}' | sort -u)
```
