#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// Swift sees the factory as an initializer, which an @implementation in
// Swift cannot provide, so it is written here.
@implementation NSDraggingImageComponent (NSDraggingImageComponentFactory)

+ (NSDraggingImageComponent *)draggingImageComponentWithKey:(NSDraggingImageComponentKey)key {
    return [[self alloc] initWithKey:key];
}

@end
#endif
