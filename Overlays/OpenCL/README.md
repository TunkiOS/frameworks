# OpenCL

The Swift overlay of the `OpenCL` module: `clSetKernelArgsListAPPLE`, the
variadic form of Apple's extension for setting a kernel's arguments in one
call. Swift does not import C varargs, so the overlay passes Swift's
`CVarArg` values through the `va_list` form, `clSetKernelArgsVaListAPPLE`.
Its declaration is the module's public API and binary interface; the body
is this project's own. It covers what the Swift 5.0 overlay Xcode ships
has.

It is compiled as the module `OpenCL` over the SDK's C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh OpenCL <output directory>

which writes `libswiftOpenCL.dylib`, installed as
`/usr/lib/swift/libswiftOpenCL.dylib`. `swiftc-flags` makes it
force-loadable (`-autolink-force-load`).

Platforms: OpenCL exists only in the macOS SDK. The iOS and iOS simulator
SDKs have no OpenCL headers, so those targets do not build.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftOpenCL.tbd`: nothing is missing.
