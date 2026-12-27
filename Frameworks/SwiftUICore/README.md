# SwiftUICore

The framework under SwiftUI: views, layout, the
environment, animation, gestures, shapes, text and the graph that drives
them, from a vendored copy of OpenSwiftUI (MIT, see `LICENSE`). It is
compiled with SwiftUI's ABI name, as the SDK's is, into a library of its
own.

- `Sources/SwiftUICore`: the Swift module.
- `Sources/SwiftUI_SPI`: its C and Objective-C helpers and the shims of
  system interfaces it calls.
- `Sources/SwiftUIMacros`: its macros (`@Entry` and the like), built for the
  host.

`Frameworks/SwiftUI/Package.swift` builds it with the rest of the stack, and
`Scripts/build-swiftui.sh` links it; `Frameworks/SwiftUI/README.md` says
where the sources come from and what was changed.

## A library under UIKit

`Scripts/build-swiftui.sh` links this module, `SwiftUI_SPI`, AttributeGraph
and RenderBox into SwiftUICore.framework, at the install name the SDK's has:
`/System/Library/Frameworks/SwiftUICore.framework/Versions/A/SwiftUICore` on
macOS and Mac Catalyst alike (there is none under `System/iOSSupport`),
without `Versions/A` on iOS. SwiftUI.framework links it and re-exports it.

UIKit is over SwiftUICore, on the system and here: this repository's binds
`EnvironmentKey`'s protocol descriptor, for its `UITraitBridgedEnvironmentKey`
(`Frameworks/UIKit/README.md`). It is built against the SDK's SwiftUICore, and
`Scripts/test-swiftuicore.sh` checks that this one has what it binds. So
nothing here links UIKit, or AppKit on macOS, where the system's does not
either; the build stops if the library has a load command for one of them. What
it uses of theirs:

- The text classes both kits share (`NSParagraphStyle`,
  `NSMutableParagraphStyle`, `NSTextAttachment`, `NSStringDrawingContext`,
  `NSAdaptiveImageGlyph` and its attribute's name,
  `NSTextGraphicsContextProvider`) come from
  [UIFoundation](../UIFoundation/README.md), which the library links.
- `NSTextEncapsulation` and `NSTextEncapsulationAttributeName` are private to
  the system, and no framework of this repository has them. They are looked
  up by name when a text with an encapsulation is drawn
  (`Sources/SwiftUI_SPI/Shims/UIFoundation/NSTextEncapsulation.m`): linking
  them would keep the library from loading where they are missing. Without
  them the text is drawn without its encapsulation.
- Classes such as `UIColor` were already looked up by name.
- What only SwiftUI has, such as the environment's defaults, is reached
  through `Sources/SwiftUI_SPI/Util/CoreGlue.m`, which loads SwiftUI by its
  install name the first time it is needed, and stops the program if it is
  not there. On Mac Catalyst 27.0 the system's does so too: a program linked
  to SwiftUICore alone has neither SwiftUI nor UIKit loaded until it makes an
  `EnvironmentValues`. On macOS 27.0 the system's makes one without loading
  SwiftUI; this one loads it.

The framework has the module's Swift interface, for what is built on it
alone. A program must name this library to the linker, and SwiftUI too if it
uses it: a linker given only SwiftUI looks for the re-exported library in the
SDK. `Scripts/test-swiftuicore.sh <directory of the built frameworks>` checks
the two libraries and builds `Tests/CoreClient.swift` against the framework,
for every target, and runs it on macOS and Mac Catalyst.

This library does not have every name the system's has. The system's AppKit
and UIKit bind some of the missing ones, so on a Mac they must not be given
this library: a program that hosts a view stops if it is run with the
directory of the built frameworks in `DYLD_FRAMEWORK_PATH`.
`Scripts/stage-swiftui-for-mac.sh` makes a directory to run such a program
with; `Frameworks/SwiftUI/README.md` ("Running on a Mac") has the details.

The frameworks under this one have to export what it binds, private names of
the system's included, or the loader stops the program before it starts. It
binds such names from QuartzCore and Core Text, and this repository's have
them. `Tests/ABI/<Framework>-symbols.txt` lists all it binds from those two and
UIFoundation: `Scripts/test-swiftuicore.sh` fails when it binds a name that
isn't listed, and the tests of each framework when it doesn't export one that
is (`Scripts/check-swiftuicore-symbols.sh`). On iOS there is no Core Text of
this repository's yet, so there it is over another. This repository's
CoreGraphics isn't among them: it lacks much of what SwiftUICore and UIKit
bind, and its own README lists what it has.

The headers in `include/` are the SDK's public C and Objective-C interface,
and `Sources/Placeholders.m` its placeholders, as for every scaffolded
framework; the Swift build doesn't use them.
