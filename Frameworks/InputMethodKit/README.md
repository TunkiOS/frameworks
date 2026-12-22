# InputMethodKit

The public C and Objective-C interface of InputMethodKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 4 headers, with the declarations the SDK fixes.
- Placeholders for 3 classes and 0 functions (`Sources/Placeholders.m`).
- 7 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject candidates:]`, `-[NSObject commitComposition:]`, `-[NSObject composedString:]`, `-[NSObject didCommandBySelector:client:]`, `-[NSObject handleEvent:client:]`, `-[NSObject inputText:client:]`, `-[NSObject inputText:key:modifiers:client:]`, `-[NSObject originalString:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh InputMethodKit .build/scaffolds/InputMethodKit
Scripts/check-scaffold.py InputMethodKit
```
