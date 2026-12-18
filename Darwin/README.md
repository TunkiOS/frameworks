# Darwin

The Swift overlay of the C library: `DarwinBoolean`, `POSIXErrorCode`,
`MachErrorCode` and `errno`, the `<math.h>` overloads for `Float` and
`Float80` and the generic ones over `FloatingPoint`, the `<float.h>` and
`<math.h>` constants, `stdin`/`stdout`/`stderr`, the fixed forms of
`open`, `openat`, `fcntl`, `ioctl` and `sem_open`, `dprintf` and
`snprintf`, the file modes, signal handlers and terminal ioctl requests the
headers define as macros, `timeval`/`timespec` and `Duration`, and
`audit_token_t` as a value. Its declarations are the module's public API and
binary interface, which programs built against the SDK link to; the code
behind them is this project's own, written from the API in the macOS SDK's
`Darwin.swiftinterface` and the interfaces of the modules newer SDKs split
it into (`_DarwinFoundation1`, `_DarwinFoundation2`, `_DarwinFoundation3`,
`_Builtin_float`). It covers what the Swift 5.0 overlay Xcode ships as a
file has, and the newer API beside it.

It is compiled as the module `Darwin` over the SDK's C headers:

    OVERLAY_PLATFORM=macosx OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Darwin <output directory>

which writes `libswiftDarwin.dylib`, installed as
`/usr/lib/swift/libswiftDarwin.dylib`. It builds for `x86_64-apple-macos15.0`,
`arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`.

`include/` holds an interface for each split module that is the C module
alone: the SDK's Swift overlays of them declare, under the module name
`Darwin`, what this overlay declares itself, and would collide with it.

`Scripts/check-overlay.sh` compares its symbols with the SDK's `.tbd`
stubs; with all of them nothing is missing:

    Scripts/check-overlay.sh <dylib> "$(xcrun --sdk macosx --show-sdk-path)"/usr/lib/swift/libswift{Darwin,_DarwinFoundation1,_DarwinFoundation2,_DarwinFoundation3,_Builtin_float}.tbd

Programs built against a newer SDK link the split libraries
(`libswift_DarwinFoundation1.dylib` and the rest) by name, where the SDK's
`libswiftDarwin` re-exports them; this one library defines all their
symbols, so a runtime directory needs those names to lead here.

How some of it behaves:

- A variadic C function (`open` with a mode, `fcntl` and `ioctl` with an
  argument, `sem_open`) is called through a C function of the library's
  own (`Sources/Variadic.c`), which passes the extra argument as a
  variadic one: arm64 passes it on the stack, not in a register.
- `fork()` and `vfork()` call the C functions; Swift marks them unavailable
  to programs, so none do.
- `TIOCGETD` and `TIOCSETD` are `<sys/ttycom.h>`'s requests, not the old
  ones `USE_OLD_TTY` defines; every other request is computed as `_IO`,
  `_IOR` and `_IOW` compute it, `TIOCREMOTE` (gone from the headers) as it
  was.
- `ilogb` answers as the C function does for zero, NaN (`INT_MIN`) and
  infinity (`INT_MAX`).
- `errno` is read and written where `__error()` points; `environ` is
  `*_NSGetEnviron()`.
