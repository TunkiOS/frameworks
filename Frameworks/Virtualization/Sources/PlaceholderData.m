// The constants Virtualization exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <Virtualization/Virtualization.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");
__asm__(".linker_option \"-framework\", \"vmnet\"");

const NSErrorDomain VZErrorDomain = @"VZErrorDomain";
