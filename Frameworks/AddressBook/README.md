# AddressBook

The public C and Objective-C interface of AddressBook for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 20 headers, with the declarations the SDK fixes.
- Placeholders for 10 classes and 96 functions (`Sources/Placeholders.m`).
- 121 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject actionProperty]`, `-[NSObject performActionForPerson:identifier:]`, `-[NSObject shouldEnableActionForPerson:identifier:]`, `-[NSObject titleForPerson:identifier:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AddressBook .build/scaffolds/AddressBook
Scripts/check-scaffold.py AddressBook
```
