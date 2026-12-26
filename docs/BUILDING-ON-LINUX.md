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
  separate `codesign` step is needed. For x86_64, which macOS runs unsigned
  too, it signs when given `-adhoc_codesign`, as the standard library's
  scripts do.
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
- **Sysroot:** `Scripts/darwin-sysroot.sh` assembles one from `Sysroot/`:
  this repository's own headers and module maps for the C library,
  libdispatch, the Objective-C runtime, CoreFoundation and Foundation, and
  link stubs written from its symbol lists. It takes a few seconds and runs
  on Linux; no Mac, Xcode or SDK is involved. `Sysroot/README.md` says how
  the headers are written and checked. Nothing in the sysroot is a library:
  what is built against it links through the stubs and loads the system's
  libraries where it runs. One sysroot serves arm64 and x86_64.
- **C++ headers:** the one thing the sysroot fetches is libc++'s headers,
  from the LLVM project at the release the Swift toolchain's clang is built
  from (Apache-2.0 with LLVM exceptions), with a site configuration of ours
  that keeps macOS's libc++ ABI. `.build/darwin-sysroot/SOURCE` records the
  commit.

The Swift side, the runtime, the Darwin, ObjectiveC, Dispatch,
CoreFoundation, os and Foundation overlays and Combine, is built against
the sysroot and joins it in `usr/lib/swift`.

The standard library is built in two steps, because two of its fourteen
libraries, `libswift_Differentiation` and `libswiftRuntime`, import the
Darwin overlay, which is itself compiled against the standard library:

1. `Scripts/build-swift-runtime.sh macosx-arm64` (or `macosx-x86_64`) builds
   the other twelve.
2. With those and the Darwin overlay in the sysroot,
   `Scripts/build-swift-runtime-late.sh` compiles the two from the same
   release's sources. They export what a Mac's build of them does. As there,
   `libswiftRuntime` binds `errno` to `libswift_errno`, which macOS has since
   15.0. `libswift_Differentiation` calls the math functions of
   `libswiftDarwin`, which a Mac's build has inlined from the SDK's module;
   macOS exports every one it calls.

Nothing that ships needs the first step's modules and shims: the
`swift-stdlib-linux` job uploads the fourteen libraries alone, and a release
takes its x86_64 standard library from there.

## Running it

Assemble the sysroot (with `git`, `python3` and network access), and build
the image:

```bash
Scripts/darwin-sysroot.sh
```

```bash
docker build -t darwin-cross Docker/darwin-cross
```

```bash
docker run --rm -v "$PWD:/src" -w /src -e DARWIN_SYSROOT=/src/.build/darwin-sysroot/MacOSX.sdk darwin-cross Scripts/test-darwin-cross.sh
```

The image takes a while: it builds libtapi and cctools. In
`.github/workflows/build.yml` the `darwin-sysroot` job assembles the sysroot
first and uploads it, and every job that compiles for Darwin on Linux
downloads it: `darwin-cross-linux`, which builds and caches the image and
runs the third command, then `swift-stdlib-linux`, for arm64 and x86_64, and
`overlays-linux`.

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
exports. A symbol the sysroot's stubs lack stops the link instead; if macOS
exports it, it goes in `Sysroot/exports/extra.txt` (`Sysroot/README.md`).

`Scripts/darwin-toolchain.sh` chooses its path by the host: on a Mac it
uses `xcrun`; elsewhere it reads `DARWIN_SYSROOT` and `DARWIN_CCTOOLS` and
calls the toolchain on `PATH`, so the build scripts that source it work on
both.

## Limits

- macOS targets only. The sysroot has no iOS or Mac Catalyst headers or
  stubs, so iOS, simulator and zippered builds still need a Mac.
- The sysroot declares what is built on it so far, not everything the macOS
  SDK has. `Sysroot/README.md` lists what is left out and how to add to it.
  Checking an addition against macOS takes a Mac; using it does not.
- Foundation needs a macOS 26 target, as swift-foundation's manifest does.
