// The old popover controller's delegate protocol, as the runtime knows it.
//
// Swift cannot name the protocol (the SDK makes it unavailable there), so nothing in this framework's Swift
// classes refers to it, and a protocol that no compiled code refers to is left out of the library: a program
// that looks it up by name, or asks for its methods' type encodings, would find none.
//
// QUIRK: the system's library has the protocol under its name (objc_getProtocol gives it, with the methods
// the header declares); observed on Mac Catalyst 27.0, pinned by testInoutPopoverArguments in
// Tests/DeclarationAttributeTests.swift.

#import <UIKit/UIKit.h>

// Referring to the protocol is what makes the compiler put it in the library, where the runtime registers
// it as the library is loaded.
__attribute__((used)) static Protocol *UIKitPopoverControllerDelegateProtocol(void) {
    return @protocol(UIPopoverControllerDelegate);
}
