# HIServices

The public C and Objective-C interface of HIServices for 64-bit macOS. Nothing in that library has behavior yet:
every function and method stops the program when it is called.

## What is here

- 20 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 171 functions (`Sources/Placeholders.m`).
- 27 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `DisposeIconActionUPP`, `DisposeIconGetterUPP`, `InvokeIconActionUPP`, `InvokeIconGetterUPP`, `NewIconActionUPP`, `NewIconGetterUPP`.
- Constants whose value could not be read here: `kAXTrustedCheckOptionTargetBundleIdentifier`, `kAXTrustedCheckTargetAllApplications`.
- Exports that no public header declares, and any Swift interface.

## The library for Linux

`Scripts/build-hiservices-32.sh` builds HIServices for Linux, for 32-bit i386 and
ppc and for the machine's own x86_64 or aarch64,
with HIView's shapes (`HIShape.h`) and the Pasteboard Manager (`Pasteboard.h`),
and for the 32-bit processors the Icon Utilities and Icon Services, and nothing else so far. A shape is a Core
Foundation object over Graphite's `Shape`; `HIShapeGetAsQDRgn`, `HIShapeCreateWithQDRgn`
and `HIShapeSetQDClip` use QuickDraw's regions in the same Graphite library, and
`HIShapeReplacePathInCGContext` our Core Graphics for Linux.

A pasteboard reference is a Core Foundation object over Graphite's `Pasteboard`.
References of one name share their contents, which live in the process: no other
program sees them, and they are gone when it ends. The clipboard pasteboard and
the Scrap Manager's clipboard are one, through Graphite's `ClipboardLink`, and
so are the find pasteboard and the find scrap: the scrap's flavors are those
of the first item, for the four-character types that Apple's list of
system-declared identifiers gives an identifier; other types and items stay
on the side that put them. A change through the scrap leaves the pasteboard
with no owner. How the two show through each other is our own rule. An item
with plain text gives it in the other plain text flavors too (UTF-16, UTF-8,
UTF-16 with a byte order mark and classic Mac text), listed after its own and
flagged `kPasteboardFlavorSystemTranslated`; which flavors stand in for which
is also ours. The reference that cleared a pasteboard
last owns it and may put flavors; another reference is answered
`badPasteboardSyncErr` by the calls that read items until it calls
`PasteboardSynchronize`. Which calls answer that, and `paramErr` from
`PasteboardCopyPasteLocation` with no location set, are ours: Apple's reference
doesn't say.

The 32-bit library has the Icon Utilities of `Icons.h` that the current SDK no
longer declares (`Sources32/Icons.swift`): icon suites and icon caches,
plotting them and the icons of resources in the current port
(`PlotIconSuite`, `PlotIconID`, `PlotIconMethod`, `PlotIconHandle`,
`PlotIcon`), hit testing and regions (`PtInIconSuite`, `RectInIconSuite`,
`IconSuiteToRgn` and those for an ID and a getter), the labels, and the data of
icon families. Which member is plotted, how it is aligned, transformed,
labelled and blended, and what is in an icon family, are Graphite's
(`IconDrawing`, `IconSuite`, `IconFamily`, `IconLabel`), which follows Mac OS X
10.5.8. An icon suite is a handle of CarbonCore's Memory Manager, whose members
are the program's handles; the resources are CarbonCore's Resource Manager's.
The labels are the seven of that system, with its names in English: there are
no preferences for them here. `PlotSICNHandle` draws nothing, as that system
drew nothing. The three calls that take a point are in `Sources32/Icons.c`,
since Swift can't spell a structure passed by value.

`GetCIcon` reads a 'cicn' resource into a color icon record: a handle whose
pixel map has a handle of its color table, whose two bitmaps' bits follow the
record, and whose last field is a handle of the pixels; Graphite's
`ColorIconStorage` lays it out. `PlotCIcon` plots such a record where its mask
is, stretched or shrunk to the rectangle, from what `GetCIcon` read: changes a
program makes to the record's pixels or colors afterwards aren't seen, and a
record it built itself isn't plotted. `PlotCIconHandle` answers `unimpErr` for
an alignment or a transform, which aren't applied to color icons here.

Icon Services is there too for the 32-bit processors, all of it from this
library, as `Icons.h` declared it then (`Sources32/IconRefs.swift`). An
`IconRef` is the address of an icon reference in the table that Graphite keeps
for the process (`IconReferenceTable`), whose registry follows Mac OS X 10.5.8:
icons registered by creator and type, counted by their owners, overridden,
composited and varied. Here are the files and the drawing: a file's own icon is
what Graphite's `IconFamily(ofItemAt:)` finds (its custom icon, its bundle's,
or the .icns file it is); `PlotIconRef` plots in the current port, and
`PlotIconRefInContext` draws the plot as an image through Core Graphics
(`Sources32/Icons.c`), without looking at the label color or the flags.

Nothing is registered to begin with: there is no desktop database and there
are no system icons, so `GetIconRef` for a creator and type that the program
didn't register, `GetIconRefFromFolder` and `GetIconRefFromComponent` give an
icon with no data, which plots nothing. `GetIconRefFromTypeInfo` looks at the
creator and type alone, `GetIconRefFromFileInfo` at the file alone, with label
0. `FlushIconRefs` and `FlushIconRefsByVolume` have nothing to flush, and
`SetCustomIconsEnabled` is remembered and changes no icon.

```sh
Scripts/build-hitoolbox-32-swift.sh i386
Scripts/build-coregraphics-32.sh i386
Scripts/build-hiservices-32.sh i386
Scripts/test-hiservices-32.sh i386
```

For 64 bits, after `Scripts/build-coregraphics-32.sh x86_64`:

```sh
Scripts/build-hiservices-32.sh x86_64
Scripts/test-hiservices-32.sh x86_64
```

`Tests/Load32.c` is the test. What it expects is what the same program, built for
64 bits, finds in macOS 27.0.1's library. Where that stops the program for a NULL
shape, this answers as for an empty one.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh HIServices .build/scaffolds/HIServices
Scripts/check-scaffold.py HIServices
```
