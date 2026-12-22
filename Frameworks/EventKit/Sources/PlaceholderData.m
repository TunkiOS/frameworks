// The constants EventKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <EventKit/EventKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const EKErrorDomain = @"EKErrorDomain";
NSString *const EKEventStoreChangedNotification = @"EKEventStoreChangedNotification";
