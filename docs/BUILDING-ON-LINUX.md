# Building on Linux

The Mach-O libraries in this repository can be built on Linux, without
Xcode or Apple's SDK. This is a work in progress. Today the setup compiles
and links C and Objective-C code for `arm64-apple-macos15.0`, Swift's
runtime and standard library, the Darwin, ObjectiveC, CoreFoundation and
Dispatch overlays, and Combine.framework. The os overlay and Foundation (for
`arm64-apple-macos26.0`) are being brought up; the frameworks come next.

## What it uses

- **Compilers:** swift.org's Linux toolchain (the `swift:6.4` image). Its
  `swiftc` and `clang` already emit Mach-O for every Darwin architecture
  when given an Apple target triple.
- **Linker and Mach-O tools:** ld64, `lipo`, `otool`, `install_name_tool`
  and the rest of cctools, from
  [cctools-port](https://github.com/tpoechtrager/cctools-port) with
  [apple-libtapi](https://github.com/tpoechtrager/apple-libtapi) so that
  ld64 reads `.tbd` stubs. `Docker/darwin-cross/Dockerfile` builds them at
  pinned tags into `/opt/cctools`. They stay off `PATH`, because their `ld`
  would replace the host's linker; the scripts find them through
  `DARWIN_CCTOOLS`. ld64 signs arm64 output ad hoc when it links, so no
  separate `codesign` step is needed.
- **Foundation's packages:** `Scripts/build-foundation.sh` fetches
  swift-foundation, swift-foundation-icu and swift-collections at the
  commits it pins, as on a Mac. SwiftPM cannot build them for a Darwin
  target against the sysroot, so `Scripts/foundation-linux.sh` compiles
  them directly: the C shims, ICU (C++17, over the sysroot's libc++
  headers, with its data compiled in) and the swift-collections modules
  Foundation uses, with the one they share, each with the settings its
  own `Package.swift` gives it and those SwiftPM adds to a debug build.
  The one macro Foundation expands, `@Observable`, runs in the Linux
  toolchain's own plugin, `lib/swift/host/plugins/libObservationMacros.so`;
  Foundation's own macros are only declared, so they are not built.
- **Sysroot:** `Scripts/darwin-sysroot.sh` builds one from
  [PureDarwin](https://github.com/PureDarwin/PureDarwin) with Nix, in the
  `nixos/nix` image, at a pinned commit. It holds PureDarwin's open-source
  SDK (C and Objective-C headers, and `.tbd` stubs) and the libSystem,
  libobjc, libc++, CoreFoundation and Foundation it builds. The clang module
  maps for ObjectiveC, Dispatch, CoreFoundation and Foundation are written
  by the script. The sysroot is a build input, like Xcode's SDK on a Mac:
  nothing from it is committed or shipped. Its headers come from Apple's
  open-source releases under the APSL; `.build/darwin-sysroot/SOURCE`
  records the commit and the Nix store paths it came from.

Swift needs more of the dispatch headers than PureDarwin's give, which
are an older libdispatch release. From `Scripts/sysroot`, the script adds
API notes that give their declarations the Swift names the macOS SDK gives
them (made on a Mac from the SDK's declarations alone, by
`Scripts/dispatch-apinotes.py`), and a header of ours with the typed queue
initializers the Dispatch overlay builds on. It also changes one line of
`dispatch/queue.h`, to declare the serial-executor class that serial
queues descend from in the macOS SDK.

The macOS SDK's ObjectiveC module comes with API notes that say, among
other things, that NSObject's `-init` and `+new` never return nil and that
`-description` is never nil; without them Swift imports every initializer
NSObject passes down as failable. `Scripts/objc-apinotes.py`, run on a Mac,
reads those notes as data and writes `Scripts/sysroot/ObjectiveC.apinotes`
for what PureDarwin's objc headers declare (`Scripts/objc-apinotes.py
path/to/usr/include/objc report.txt`), and `Scripts/darwin-sysroot.sh`
installs it beside the module's map in `usr/include/objc`, where clang
looks for it.
PureDarwin's libsystem_malloc exports the typed allocation functions
(`malloc_type_malloc` and the rest) that swift-foundation's `Data` calls,
but its headers do not declare them; `Scripts/sysroot/_malloc_type.h`
does, with the SDK's names and layout, in `Darwin.C`.

PureDarwin's Foundation headers come with no API notes, so Swift would see
their classes and types by their Objective-C names (`NSBundle`,
`NSComparisonResult`, `NSPropertyListFormat`) rather than `Bundle`,
`ComparisonResult` and `PropertyListSerialization.PropertyListFormat`.
`Scripts/foundation-apinotes.py`, run on a Mac, reads which Swift names the
macOS SDK gives Foundation's declarations, from its header attributes and
its API notes, taking names only, and writes `Scripts/sysroot/Foundation.apinotes`
for what PureDarwin's headers declare. Where PureDarwin's type is the SDK's
without nullability or generics, the notes add those. It lists what the
SDK names and PureDarwin lacks in a report. `Scripts/sysroot/_Foundation_sysroot_additions.h`
declares, in the SDK's forms, what Foundation's Swift sources use and
PureDarwin lacks: classes such as `NSPresentationIntent`, the Markdown
parsing options, some constants and enumerators, conformances the SDK's
classes declare, and properties where PureDarwin has only accessor
methods (the notes make those methods Swift-private). The script copies
both into `Foundation.framework/Headers` and names the header in the
module map. `Scripts/foundation-headers.py` then gives a few of
PureDarwin's declarations the SDK's forms: `NSStringEncoding` as an
`NSUInteger`, `requiresSecureCoding` as a property, type parameters on
forward class declarations, and CoreGraphics out of `NSGeometry.h` for
Swift. The classes and constants the header declares that PureDarwin's
Foundation and CoreFoundation do not export are in `Scripts/sysroot/exports`.

To regenerate the notes, give the script PureDarwin's Foundation headers
as its package installs them, the additions header and a report path:

```bash
Scripts/foundation-apinotes.py path/to/usr/include/Foundation \
    Scripts/sysroot/_Foundation_sysroot_additions.h report.txt
```

It builds the Foundation module from those headers with the notes before
it finishes, and leaves out any type note clang cannot apply.

The os overlay and Foundation import modules that the macOS SDK has beside
Darwin, `MachO`, `os` (with `os.lock`, `os.log`, `os.signpost` and
`os.workgroup`), `os_object` and `os_workgroup`, and `Darwin.sysdir` inside
it. The script writes them much as the SDK's module maps arrange them (one
difference: `uuid/uuid.h` is part of `Darwin.C` here), with API notes
that give the os module's declarations their Swift names (`OSLog`,
`OSLogType`, `OSSignpostType`). PureDarwin has no `os/signpost.h` and no
`removefile.h`, so the script installs headers of ours from
`Scripts/sysroot` that declare what the os overlay and Foundation use, with
the names, types and values of the SDK's declarations. If PureDarwin's
`os/lock.h` predates the unfair lock's options, a third header of ours
declares their type, `os_unfair_lock_flags_t`, in `os.lock`.

PureDarwin's `os/log.h` is xnu's, and the script gives three of its
declarations the macOS SDK's forms: the log handle is declared with
`OS_OBJECT_DECL_SWIFT`, so that Swift sees the class `OSLog` and not only a
protocol, `OS_LOG_DISABLED` is the address of `_os_log_disabled` rather
than `NULL`, and `os_log_type_enabled`, which it lacks, is declared
(`OSLog.isEnabled(type:)` in Swift). The C library declares its clock ids
as enumerators (`_CLOCK_REALTIME`) with macros of their plain names, which
Swift does not import, so the module `Darwin`'s API notes give the
enumerators those names, as the SDK's do.

Some symbols that macOS's libraries export are missing from PureDarwin's,
such as that class in libdispatch and its workgroup functions, and
libc's `kOSThermalNotificationPressureLevelName`, whose header PureDarwin
installs.
`Scripts/sysroot/exports` lists the ones this repository's code links to,
with names from the macOS SDK's `.tbd` stubs. The script links each library
it names through a stub of its exports, made by `llvm-readtapi`, with those
symbols added, so that they bind to the same library as against Xcode's
SDK. A library PureDarwin does not build at all (libremovefile) gets a stub
of its own, which libSystem's stub re-exports, as libSystem does on macOS.

Only C and Objective-C headers, `.tbd` stubs and dylibs are taken from
PureDarwin. The Swift side, the runtime, the Darwin, ObjectiveC,
Dispatch, CoreFoundation, os and Foundation overlays and Combine, is this
repository's own and is built against the sysroot.

## Running it

```bash
Scripts/darwin-sysroot.sh arm64
```

```bash
docker build -t darwin-cross Docker/darwin-cross
```

```bash
docker run --rm -v "$PWD:/src" -w /src -e DARWIN_SYSROOT=/src/.build/darwin-sysroot/MacOSX.sdk darwin-cross Scripts/test-darwin-cross.sh
```

The first two take a long time: Nix builds whatever PureDarwin's binary
cache does not have, and the image builds libtapi and cctools. The
`darwin-cross-linux` job in `.github/workflows/build.yml` runs all three
and caches the image and the sysroot.

Foundation is built in the same image once the runtime and the overlays it
imports are in the sysroot's `usr/lib/swift` (the `overlays-linux` job
shows how they get there):

```bash
docker run --rm -v "$PWD:/src" -w /src -e DARWIN_SYSROOT=/src/.build/darwin-sysroot/MacOSX.sdk \
    -e OVERLAY_PLATFORM=macosx -e OVERLAY_TARGET=arm64-apple-macos26.0 \
    darwin-cross bash Scripts/build-foundation.sh .build/foundation-linux
```

A framework is built the same way once Foundation's module and library are
in the sysroot's `usr/lib/swift` too, for the target Foundation was built
for (the job's "Build BackgroundTasks" step):

```bash
docker run --rm -v "$PWD:/src" -w /src -e DARWIN_SYSROOT=/src/.build/darwin-sysroot/MacOSX.sdk \
    -e FRAMEWORK_TARGET=arm64-apple-macos26.0 \
    darwin-cross Scripts/build-implemented-framework.sh BackgroundTasks .build/frameworks-linux
```

What is built this way can be checked on a Mac, from the job's artifacts:
`Scripts/check-sdk-bindings.py <binary>...` says whether each symbol a
binary binds to a library is one the macOS SDK's stub of that library
exports. PureDarwin's libraries export a few symbols macOS's do not; one
that a binary bound there keeps it from loading on a Mac, and is listed as
hidden in `Scripts/sysroot/exports`.

`Scripts/darwin-toolchain.sh` chooses its path by the host: on a Mac it
uses `xcrun`; elsewhere it reads `DARWIN_SYSROOT` and `DARWIN_CCTOOLS` and
calls the toolchain on `PATH`, so the build scripts that source it work on
both.

## Limits

- macOS targets only. PureDarwin's SDK has no iOS or Mac Catalyst tree,
  so iOS, simulator and zippered builds still need a Mac.
- The sysroot is built for one architecture at a time.
- Foundation needs a macOS 26 target, as swift-foundation's manifest does,
  and builds over the sysroot's Objective-C Foundation headers and link
  stub, which are PureDarwin's, with the additions above: what they lack
  of Apple's Foundation API, and Foundation's Swift sources do not use,
  is missing from it too.
