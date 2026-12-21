#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift sees the factory as an initializer, which an @implementation in
// Swift cannot provide, so it is written here.
@implementation NSCIImageRep (NSCIImageRepFactory)

+ (instancetype)imageRepWithCIImage:(CIImage *)image {
    return [[self alloc] initWithCIImage:image];
}

@end
#endif
