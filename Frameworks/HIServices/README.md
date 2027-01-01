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
and nothing else so far. A shape is a Core
Foundation object over Graphite's `Shape`; `HIShapeGetAsQDRgn`, `HIShapeCreateWithQDRgn`
and `HIShapeSetQDClip` use QuickDraw's regions in the same Graphite library, and
`HIShapeReplacePathInCGContext` our Core Graphics for Linux.

A pasteboard reference is a Core Foundation object over Graphite's `Pasteboard`.
References of one name share their contents, which live in the process: no other
program sees them, they are gone when it ends, and the clipboard pasteboard is
not the Scrap Manager's clipboard yet. The reference that cleared a pasteboard
last owns it and may put flavors; another reference is answered
`badPasteboardSyncErr` by the calls that read items until it calls
`PasteboardSynchronize`. Which calls answer that, and `paramErr` from
`PasteboardCopyPasteLocation` with no location set, are ours: Apple's reference
doesn't say.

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
