# PermissionKit

The Swift overlay of the `PermissionKit` module, for programs built against
the SDK. `Sources/Declarations.swift` is generated from the SDK's module
interface by `Scripts/stub-interface.py`, which keeps the declarations (the
module's binary interface) and gives each a placeholder body that stops the
program. The behavior is to be written from documentation and observation,
member by member; until then calling into the module stops.

Build it with:

    OVERLAY_TARGET=arm64-apple-macos26.1 Scripts/build-overlay.sh PermissionKit <output directory>

The framework has no C interface, so the build compiles it without an
underlying module.

Not yet exported, as the SDK's stub lists them (`Scripts/check-overlay.sh`
reports 50): members the interface does not show, such as ones used only
inside the framework, and the metadata for types the stub lists separately.
