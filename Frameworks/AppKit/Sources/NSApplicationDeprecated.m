#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The application's members from before Mac OS X 10.0's sheets, which Swift does not import.

@implementation NSApplication (NSApplicationDeprecated)

- (NSInteger)runModalForWindow:(NSWindow *)window relativeToWindow:(NSWindow *)docWindow {
    return [self runModalForWindow:window];
}

- (NSModalSession)beginModalSessionForWindow:(NSWindow *)window relativeToWindow:(NSWindow *)docWindow {
    return [self beginModalSessionForWindow:window];
}

@end
#endif
