#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The smallest normal float: a size no row or column would be given.
const CGFloat NSGridViewSizeForContent = 1.1754943508222875e-38;
#endif
