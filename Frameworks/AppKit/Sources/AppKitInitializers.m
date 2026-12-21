#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

@implementation NSObject (AppKitInitializers)

- (instancetype)initCompatReplacedBy:(id)replacement {
    // The receiver is initialized before it goes, so that it is released as a whole object.
    __unused id initialized = [self init];
    return replacement;
}

@end
#endif
