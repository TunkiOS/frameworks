// The constants InputMethodKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <InputMethodKit/InputMethodKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

const NSString *IMKCandidatesOpacityAttributeName = @"IMKCandidatesOpacityAttribute";
const NSString *IMKCandidatesSendServerKeyEventFirst = @"IMKCandidatesSendServerKeyEventFirst";
const NSString *IMKControllerClass = @"InputMethodServerControllerClass";
const NSString *IMKDelegateClass = @"IMKKeyboardServiceDelegate";
const NSString *IMKModeDictionary = @"InputMethodServerModeDictionary";
const NSString *kIMKCommandClientName = @"IMKCommandClient";
const NSString *kIMKCommandMenuItemName = @"IMKCommandMenuItem";
