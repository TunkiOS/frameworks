# Building on Linux

The Mach-O libraries in this repository can be built on Linux, without
Xcode or Apple's SDK. This is a work in progress. Today the setup compiles
and links C and Objective-C code for `arm64-apple-macos15.0`; the Swift
runtime, the overlays and the frameworks come next.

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

Some symbols that macOS's libraries export are missing from PureDarwin's,
such as that class in libdispatch. `Scripts/sysroot/exports` lists the ones
this repository's code links to, with names from the macOS SDK's `.tbd`
stubs. The script links each library it names through a stub of its
exports, made by `llvm-readtapi`, with those symbols added, so that they
bind to the same library as against Xcode's SDK.

Only C and Objective-C headers, `.tbd` stubs and dylibs are taken from
PureDarwin. The Swift side, the runtime and the Darwin, ObjectiveC,
Dispatch, CoreFoundation and Foundation overlays, is this repository's own
and is built against the sysroot.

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

`Scripts/darwin-toolchain.sh` chooses its path by the host: on a Mac it
uses `xcrun`; elsewhere it reads `DARWIN_SYSROOT` and `DARWIN_CCTOOLS` and
calls the toolchain on `PATH`, so the build scripts that source it work on
both.

## Limits

- macOS targets only. PureDarwin's SDK has no iOS or Mac Catalyst tree,
  so iOS, simulator and zippered builds still need a Mac.
- The sysroot is built for one architecture at a time.
