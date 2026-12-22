# SafariServices

The public C and Objective-C interface of SafariServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 20 headers, with the declarations the SDK fixes.
- Placeholders for 15 classes and 0 functions (`Sources/Placeholders.m`).
- 6 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `SF_AVAILABLE_MAC_SAFARI`, `SF_CLASS_AVAILABLE_MAC_SAFARI`, `SF_DEPRECATED_MAC_SAFARI`, `SF_DEPRECATED_MAC_SAFARI_10_0_11_0`, `SF_ENUM_AVAILABLE_MAC_SAFARI`.
- Constants whose value could not be read here: `_SFSafariServicesAvailable`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SafariServices .build/scaffolds/SafariServices
Scripts/check-scaffold.py SafariServices
```
