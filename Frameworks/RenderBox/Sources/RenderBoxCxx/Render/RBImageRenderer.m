//
//  RBImageRenderer.m
//  RenderBox

#include <RenderBox/RBImageRenderer.h>

#if RB_OBJC_FOUNDATION

#include <RenderBox/RBColorMode.h>
#include <RenderBox/RBDisplayList.h>
#include <math.h>

RBImageRendererProperty const RBImageRendererScale = @"scale";
RBImageRendererProperty const RBImageRendererColorMode = @"colorMode";
RBImageRendererProperty const RBImageRendererOpaque = @"opaque";
RBImageRendererProperty const RBImageRendererBackgroundGPUMode = @"backgroundGPUMode";

@implementation RBNullDevice

+ (instancetype)sharedDevice {
    static RBNullDevice *device;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        device = [[RBNullDevice alloc] init];
    });
    return device;
}

- (CGImageRef)renderImageInRect:(CGRect)rect
                       options:(NSDictionary<RBImageRendererProperty, id> *)options
                      renderer:(void (RB_NOESCAPE ^)(RBDisplayList *))renderer {
    NSNumber *scaleOption = options[RBImageRendererScale];
    CGFloat scale = scaleOption ? scaleOption.doubleValue : 1;
    CGFloat width = ceil(rect.size.width * scale);
    CGFloat height = ceil(rect.size.height * scale);
    if (scale <= 0 || width <= 0 || height <= 0 || !isfinite(width) || !isfinite(height)) {
        return NULL;
    }

    RBDisplayList *list = [[RBDisplayList alloc] init];
    list.profile = 1;
    list.deviceScale = 1;
    list.contentRect = CGRectMake(0, 0, width, height);
    list.defaultColorSpace = RBColorModeWorkingColorSpace([options[RBImageRendererColorMode] intValue]);
    list.linearColors = list.defaultColorSpace == RBColorSpaceLinearSRGB;
    list.CTM = CGAffineTransformMake(scale, 0, 0, scale, -rect.origin.x * scale, -rect.origin.y * scale);
    renderer(list);

    // Display list replay into a bitmap is not implemented yet.
    return NULL;
}

- (void)renderImageInRect:(CGRect)rect
                  options:(NSDictionary<RBImageRendererProperty, id> *)options
                 renderer:(void (RB_NOESCAPE ^)(RBDisplayList *))renderer
          completionQueue:(dispatch_queue_t)queue
                  handler:(void (^)(CGImageRef _Nullable))handler {
    CGImageRef image = [self renderImageInRect:rect options:options renderer:renderer];
    dispatch_async(queue, ^{
        handler(image);
        if (image) {
            CGImageRelease(image);
        }
    });
}

@end

#endif /* RB_OBJC_FOUNDATION */
