#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The services functions. No application here registers or offers a service,
// so there is no list to refresh and no service to perform.

void NSUpdateDynamicServices(void) {}

BOOL NSPerformService(NSString *itemName, NSPasteboard *pboard) {
    return NO;
}
#endif
