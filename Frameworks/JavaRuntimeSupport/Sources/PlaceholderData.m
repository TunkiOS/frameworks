// The constants JavaRuntimeSupport exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <JavaRuntimeSupport/JavaRuntimeSupport.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"ApplicationServices\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

NSString *const JRSMenuDidReuseItemNotification = @"JRSMenuDidReuseItemNotification";
