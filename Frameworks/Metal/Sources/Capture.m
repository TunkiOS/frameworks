// Capturing what a device does, for a debugger to show. There is none here, so nothing is ever captured.
#import "Objects.h"

HIDDEN @interface MetalCaptureScope : NSObject <MTLCaptureScope>
@property (copy, atomic, nullable) NSString *label;
@property (nonatomic, readwrite) id<MTLDevice> device;
@property (nonatomic, readwrite, nullable) id<MTLCommandQueue> commandQueue;
@property (nonatomic, readwrite, nullable) id<MTL4CommandQueue> mtl4CommandQueue;
@end

@implementation MetalCaptureScope
- (void)beginScope {}
- (void)endScope {}
@end

@implementation MTLCaptureManager
+ (MTLCaptureManager *)sharedCaptureManager {
    static MTLCaptureManager *manager;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ manager = [self new]; });
    return manager;
}
- (id<MTLCaptureScope>)newCaptureScopeWithDevice:(id<MTLDevice>)device {
    MetalCaptureScope *scope = [MetalCaptureScope new];
    scope.device = device;
    return scope;
}
- (id<MTLCaptureScope>)newCaptureScopeWithCommandQueue:(id<MTLCommandQueue>)commandQueue {
    MetalCaptureScope *scope = (MetalCaptureScope *)[self newCaptureScopeWithDevice:commandQueue.device];
    scope.commandQueue = commandQueue;
    return scope;
}
- (id<MTLCaptureScope>)newCaptureScopeWithMTL4CommandQueue:(id<MTL4CommandQueue>)commandQueue {
    MetalCaptureScope *scope = (MetalCaptureScope *)[self newCaptureScopeWithDevice:commandQueue.device];
    scope.mtl4CommandQueue = commandQueue;
    return scope;
}
- (BOOL)supportsDestination:(MTLCaptureDestination)destination { return NO; }
- (BOOL)startCaptureWithDescriptor:(MTLCaptureDescriptor *)descriptor error:(NSError **)error {
    if (error) *error = MetalError(MTLCaptureErrorDomain, MTLCaptureErrorNotSupported, @"Capturing is not supported.");
    return NO;
}
- (void)startCaptureWithDevice:(id<MTLDevice>)device {}
- (void)startCaptureWithCommandQueue:(id<MTLCommandQueue>)commandQueue {}
- (void)startCaptureWithScope:(id<MTLCaptureScope>)captureScope {}
- (void)stopCapture {}
- (BOOL)isCapturing { return NO; }
@end
