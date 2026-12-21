#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The window's members from before Mac OS X 10.7. Swift does not import them,
// so they are defined here, over the newer conversions.

@implementation NSWindow (NSWindowDeprecated)

- (NSPoint)convertBaseToScreen:(NSPoint)point { return [self convertPointToScreen:point]; }

- (NSPoint)convertScreenToBase:(NSPoint)point { return [self convertPointFromScreen:point]; }

- (CGFloat)userSpaceScaleFactor { return 1; }

@end
#endif
