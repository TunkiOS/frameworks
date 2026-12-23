//
//  RBDevice.mm
//  RenderBox

#include <RenderBox/RBDevice.h>

#if RB_OBJC_FOUNDATION

#include <Foundation/Foundation.h>

@implementation RBDevice

+ (id)sharedDefaultDevice {
    // TODO
    return nil;
}

+ (id)allDevices {
    // TODO
    return nil;
}

+ (BOOL)isSupported {
    id device = [self sharedDefaultDevice];
    return device != nil;
}

- (instancetype)initWithDevice:(id<MTLDevice>)device {
    self = [super init];
    if (self) {
        // TODO
    }
    return self;
}

- (CGImageRef)renderImageInRect:(CGRect)rect
                       options:(NSDictionary<RBImageRendererProperty, id> *)options
                      renderer:(void (RB_NOESCAPE ^)(RBDisplayList *))renderer {
    return [[RBNullDevice sharedDevice] renderImageInRect:rect options:options renderer:renderer];
}

- (void)renderImageInRect:(CGRect)rect
                  options:(NSDictionary<RBImageRendererProperty, id> *)options
                 renderer:(void (RB_NOESCAPE ^)(RBDisplayList *))renderer
          completionQueue:(dispatch_queue_t)queue
                  handler:(void (^)(CGImageRef _Nullable))handler {
    [[RBNullDevice sharedDevice] renderImageInRect:rect
                                           options:options
                                          renderer:renderer
                                   completionQueue:queue
                                           handler:handler];
}

@end

@implementation RBDevice (RBShader)

- (void)compileShader:(RBShader *)shader completionQueue:(dispatch_queue_t)queue handler:(void (^)(NSError *))handler {
    if (handler) {
        dispatch_async(queue ?: dispatch_get_main_queue(), ^{
            handler([NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil]);
        });
    }
}

- (BOOL)compileShader:(RBShader *)shader error:(NSError **)error {
    if (error) {
        *error = [NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil];
    }
    return NO;
}

@end

#endif /* RB_OBJC_FOUNDATION */
