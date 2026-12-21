#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift imports eventWithCGEvent: as an initializer, which an implementation
// in Swift cannot provide, so it is defined here over the Swift engine.

extern void *_AppKitEventWithCGEvent(CGEventRef cgEvent);

@implementation NSEvent (NSEventCGEvent)

+ (NSEvent *)eventWithCGEvent:(CGEventRef)cgEvent {
    return cgEvent ? (__bridge_transfer NSEvent *)_AppKitEventWithCGEvent(cgEvent) : nil;
}

@end
#endif
