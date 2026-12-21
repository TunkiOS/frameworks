#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The screen's member from before Mac OS X 10.7, which Swift does not import.

@implementation NSScreen (NSScreenDeprecated)

- (CGFloat)userSpaceScaleFactor { return 1; }

@end
#endif
