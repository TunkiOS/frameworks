# UniformTypeIdentifiers

A clean-room implementation of the UniformTypeIdentifiers framework: Objective-C headers
(`include/UniformTypeIdentifiers`) and `UTType` written in Swift with `@objc @implementation` (`Sources`). The
factory methods are in Objective-C (`UTTypeFactories.m`), since a type has one object and Swift takes such methods
for initializers.

Swift sees the class as `UTTypeReference` (`UniformTypeIdentifiers.apinotes`), bridged to `UTType`, the structure of
the Swift interface. The same notes give its methods the names Swift has for Apple's. As with Apple's, that interface
isn't in the framework, which has no Swift module and exports no Swift symbols (`HidesSwiftSymbols`): a program finds
it in `usr/lib/swift`.

## UniformTypeIdentifiersPrivate

The logic is in `Private`, a Swift module that builds on Linux too:

- `SystemTypes.swift`: the types every program knows, with their tags, supertypes and descriptions, as `UTType`
  answers for them on macOS 27.
- `TypeDatabase.swift`: finding types by identifier and by tag, conformance, and the extension a file name needs.
- `DynamicIdentifier.swift`: the `dyn.` identifiers that hold the tag of a type nothing declares.
- `TypeDeclaration.swift`: the types a bundle's Info.plist exports and imports.

## What is not here

- Types that other installed applications declare. Only the system's types above and the main bundle's own are known.
- Localized descriptions: descriptions are in English.
- `UTTypeCodingBox`, a class the system's library exports and no header declares, and its other undocumented exports.
- The Swift interface, which is a library of its own (`Overlays/UniformTypeIdentifiers`).

## Checking

```sh
swift test --filter UniformTypeIdentifiersPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh UniformTypeIdentifiers
Scripts/check-scaffold.py UniformTypeIdentifiers
```

`Tests/main.swift` holds for the system's framework as well.
