#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

// Only the Macintosh style is left, whatever the key or responder.
NSInterfaceStyle NSInterfaceStyleForKey(NSString *key, NSResponder *responder) {
    return NSMacintoshInterfaceStyle;
}

#pragma clang diagnostic pop
#endif
