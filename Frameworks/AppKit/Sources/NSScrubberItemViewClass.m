#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The item view and the selection view add nothing to their superclass.
// Their classes are defined here because an empty Swift implementation
// would give Swift callers a second set of initializers.

@implementation NSScrubberItemView
@end

@implementation NSScrubberSelectionView
@end

#endif
