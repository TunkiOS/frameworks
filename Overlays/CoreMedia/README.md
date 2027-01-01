# CoreMedia

The Swift overlay of Core Media: `CMTime` and `CMTimeRange`'s
initializers, properties and operators, `Equatable` and `Comparable`, and
the `CMTIME_IS_…` and `CMTIMERANGE_IS_…` macros as functions, over Core
Media's C functions, as the Swift 5.0 overlay Xcode ships as a file had
them.

Core Media's Swift API has since moved into the framework itself (its
`CoreMedia.swiftmodule` is in `CoreMedia.framework`, and the SDK's
`libswiftCoreMedia.tbd` lists no Swift symbols), so the 5.0 overlay is what
`libswiftCoreMedia.dylib` must still export: programs built against an SDK
with the overlay bind these symbols to it. Beside them it has the
framework's `Hashable` conformances of both types (equal times hash alike:
1/2 and 2/4 do).

The framework's other Swift API (sample buffers, format descriptions, tags,
attachments) is declared here too, as placeholders, until the framework has
it: `Sources/Declarations.swift` is the output of `Scripts/stub-interface.py`
on the SDK's module interface, less the declarations of `Sources/Time.swift`,
and every body in it stops the program. Three changes were made by hand: the
getter of two `typeID` class properties got its placeholder body, which the
script leaves out, `Sources/InitTrampoline.swift` gives `_CMInitTrampoline`
the initializer its conforming types need, which the interface does not list,
and the clocks of audio devices are compiled for macOS alone, as the SDK's
interfaces for iOS and Mac Catalyst do not have them.
VideoToolbox and AVFoundation's overlay name these types, and what is built
over this repository's modules binds their symbols to this library; the
system has them in `CoreMedia.framework`, where
`Scripts/check-overlay.sh` against the SDK's stub of the framework reports
611 Swift symbols missing from this library.

It is compiled as the module `CoreMedia` over the SDK's C headers, as
Apple builds its overlays, so its symbols are the overlay's:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreMedia <output directory>

which writes `libswiftCoreMedia.dylib`, installed as
`/usr/lib/swift/libswiftCoreMedia.dylib`.

`swiftc-flags` gives it the `_swift_FORCE_LOAD_$_swiftCoreMedia` symbol
programs built against the overlay reference.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftCoreMedia.tbd`: nothing is missing.
