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

The rest of the module is the open-source swift-system package (Apache 2.0
license), which is not copied into this repository. This overlay therefore
does not build on its own: the package's sources have to be added to the
module's `Sources/` first, with its C shims and its availability table.

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh System <output directory>

which writes `libswiftSystem.dylib`, installed as
`/usr/lib/swift/libswiftSystem.dylib`.

Build status: with only `ABI.swift` present, every target fails, because
`FileDescriptor` is declared by the package's sources.

`Scripts/check-overlay.sh` compares the library's symbols with the SDK's
`libswiftSystem.tbd`. Not measured for this folder alone; the newer
declarations the open-source releases lack are `SensitiveRawBuffer` and,
on macOS, `Mach.Port`'s context (`init(name:context:)`, `_context`,
`relinquish()`, `withBorrowedName(body:)`).
