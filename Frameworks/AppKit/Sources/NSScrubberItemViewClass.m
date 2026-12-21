#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The item view adds nothing to its superclass yet. Its class is defined
// here because an empty Swift implementation would give Swift callers a
// second set of initializers.

@implementation NSScrubberItemView
@end

#endif
