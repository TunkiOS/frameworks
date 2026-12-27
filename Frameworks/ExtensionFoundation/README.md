# ExtensionFoundation

The public interface of ExtensionFoundation for 64-bit macOS, most of which is Swift. Nothing in it has behavior yet:
every function, method, initializer and property stops the program when it is used.

## What is here

- 2 headers, with the declarations the SDK fixes.
- The Swift interface (`Sources/Declarations.swift`): `AppExtension` and its configuration, `ConnectionHandler`,
  `AppExtensionPoint` with its monitor, attributes and result builders, `AppExtensionIdentity` and
  `AppExtensionProcess`. The protocols and the cases of enumerations can be used; the rest is stubs.
- No C functions or Objective-C classes: the SDK's headers declare none (`Sources/Placeholders.m`).

## What is not

- Behavior: extensions are neither found, started nor connected to.
- What the Swift structures hold: they have no stored properties yet.
- Exports that neither a public header nor the Swift interface declares.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ExtensionFoundation .build/scaffolds/ExtensionFoundation
Scripts/check-scaffold.py ExtensionFoundation
```
