# SafariServices

The Swift overlay of the `SafariServices` module: `SFSafariServicesAvailable(_:)`,
which tells whether the Safari Services framework is present at a given
version or newer. Its declaration is the module's public API and binary
interface, which programs built against the macOS SDK link to; the code
behind it is this project's own, written from the symbol names the
SDK's headers declare. It replaces the Swift 5.0 overlay Xcode ships as a
file.

It is compiled as the module `SafariServices` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh SafariServices <output directory>

which writes `libswiftSafariServices.dylib`.

How it works:

- The framework tells which version of it is present through two data
  symbols, `_SFSafariServicesAvailable` and `_SFSafariServicesVersion`,
  both weak imports. They are looked up with `dlsym`, so a process without
  them gets `false` rather than a failure to load.

Platforms: the function exists in the macOS SDK only. The iOS SDK's
SafariServices has no `SFSafariServicesVersion`, so the module does not
build for `arm64-apple-ios18.0` or `x86_64-apple-ios18.0-simulator`.

`Scripts/check-overlay.sh` against the SDK's `libswiftSafariServices.tbd`
reports nothing missing.
