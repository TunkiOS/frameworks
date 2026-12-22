# Contacts

The public C and Objective-C interface of Contacts for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 31 headers, with the declarations the SDK fixes.
- Placeholders for 35 classes and 0 functions (`Sources/Placeholders.m`).
- 309 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh Contacts .build/scaffolds/Contacts
Scripts/check-scaffold.py Contacts
```
