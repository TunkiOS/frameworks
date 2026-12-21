#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// A browser's cells are browser cells. The property narrows the one every
// control has, which Swift cannot override as read-only.

@implementation NSBrowser (NSBrowserCellClass)

+ (Class)cellClass {
    return [NSBrowserCell class];
}

@end
#endif
