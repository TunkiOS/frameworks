# System

The Swift overlay of the `System` module: `FileDescriptor`, `FilePath`,
`Errno`, `FileDescriptor.OpenOptions`, `FilePermissions` and the other
low-level types for calling the system's file and Mach interfaces. Its
declarations are the module's public API and binary interface, which
programs built against the SDK link to.

This folder holds only the entry points that the SDK's `libswiftSystem`
exports as throwing functions returning a `Result`, which inlinable code of
System 0.0.2 calls:

- `Sources/ABI.swift`: `FileDescriptor`'s `_duplicate(as:retryOnInterrupt:)`
  and `_read(into:retryOnInterrupt:)` under the symbols of their throwing
  forms, forwarding to the non-throwing ones.

The rest of the module is the open-source swift-system package (Apache-2.0
license, release 1.9.1), which is not copied into this repository:
`Scripts/build-system.sh` fetches it at its pinned commit and compiles it
as the module `System`, as Apple builds `libswiftSystem`, with library
evolution, the Swift 6 language mode and the package's availability table,
together with `Sources/ABI.swift` and the package's C shims.

    OVERLAY_TARGET=arm64-apple-macos15.0 Scripts/build-system.sh <output directory>

which writes `libswiftSystem.dylib`, installed as
`/usr/lib/swift/libswiftSystem.dylib`.

`Scripts/check-overlay.sh` compares the library's symbols with the SDK's
`libswiftSystem.tbd`: 19 are missing on macOS arm64, all of them newer than
the package's releases, `SensitiveRawBuffer` and, on macOS, `Mach.Port`'s
context (`init(name:context:)`, `_context`, `relinquish()`,
`withBorrowedName(body:)`).
