# XCUIAutomation

A small part of the Objective-C interface of XCUIAutomation, the framework of Xcode that UI
tests drive an application with, for 64-bit macOS: what the Swift overlay in `Overlays/XCTest`
names, which types a key with modifiers into an element. Nothing in it has behavior: every
method stops the program when it is called.

Like XCTest, it is in Xcode's platform directory, not in the SDK; see `Frameworks/XCTest`.
Its install name is Xcode's, `@rpath/XCUIAutomation.framework/Versions/A/XCUIAutomation`.

## What is here

- 3 headers, by the names Xcode's have, written by hand: the class `XCUIElement` with whether
  it exists and can be hit and its keyboard events, the modifier keys `XCUIKeyModifierFlags`,
  and the type `XCUIKeyboardKey`.
- `XCUIAutomation.apinotes`, with the Swift names of those declarations.
- Placeholders for 1 class (`Sources/Placeholders.m`), written by hand in the form
  `Scripts/scaffold-framework.py` gives.

## What is not

- The rest of XCUIAutomation: applications, queries, coordinates, devices, screenshots and the
  other classes; the protocols `XCUIElement` conforms to and its other events; the constants of
  `XCUIKeyboardKey`; and the framework's own Swift API.
- Xcode's header of `XCUIElement` imports AppKit, and this one does not.

## Checking

It is built with XCTest, which depends on it; see `Frameworks/XCTest`.
