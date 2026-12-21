#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// A path control's cell is a path cell. The property narrows the one every
// control has, which Swift cannot override as read-only.

@implementation NSPathControl (NSPathControlCellClass)

+ (Class)cellClass {
    return [NSPathCell class];
}

@end
#endif
