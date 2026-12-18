# Contacts

The Swift overlay of the `Contacts` module: `CNError`'s affected records,
record identifiers and key paths read as typed values, and `CNContact` as
`Identifiable` with its `description` and `debugDescription`. Its
declarations are the module's public API and binary interface, which programs
built against the SDK link to; the code behind them is this project's own,
written from the public interface and documentation.

It is compiled as the module `Contacts` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Contacts <output directory>

which writes `libswiftContacts.dylib`, installed as
`/usr/lib/swift/libswiftContacts.dylib`. It builds for macOS (x86_64 and
arm64), iOS and the iOS simulator.

How it works:

- `CNContact.id` is the UUID a store identifier starts with; for an
  identifier that isn't one, a UUID made from its bytes (the same one each
  time).
- `description` and `debugDescription` are Objective-C overrides added to
  `CNContact`, as the framework's interface declares them: the class,
  address, identifier and the names that were fetched.

`Scripts/check-overlay.sh` against the SDK's `libswiftContacts.tbd` (which
only re-exports the framework) reports nothing missing.
