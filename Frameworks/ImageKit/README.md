# ImageKit

The public C and Objective-C interface of ImageKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 17 headers, with the declarations the SDK fixes.
- Placeholders for 13 classes and 0 functions (`Sources/Placeholders.m`).
- 86 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `IK_AVAILABLE`, `IK_CLASS_AVAILABLE`, `IK_ENUM_AVAILABLE`.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject imageBrowser:backgroundWasRightClickedWithEvent:]`, `-[NSObject imageBrowser:cellWasDoubleClickedAtIndex:]`, `-[NSObject imageBrowser:cellWasRightClickedAtIndex:withEvent:]`, `-[NSObject imageBrowser:groupAtIndex:]`, `-[NSObject imageBrowser:itemAtIndex:]`, `-[NSObject imageBrowser:moveItemsAtIndexes:toIndex:]`, `-[NSObject imageBrowser:removeItemsAtIndexes:]`, `-[NSObject imageBrowser:writeItemsAtIndexes:toPasteboard:]`, `-[NSObject imageBrowserSelectionDidChange:]`, `-[NSObject imageRepresentationType]`, `-[NSObject imageRepresentation]`, `-[NSObject imageUID]` and 5 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh ImageKit .build/scaffolds/ImageKit
Scripts/check-scaffold.py ImageKit
```
