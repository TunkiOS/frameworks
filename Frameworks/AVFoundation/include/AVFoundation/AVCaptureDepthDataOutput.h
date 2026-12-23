#pragma once
#include <os/availability.h>
#import <AVFoundation/AVCaptureOutputBase.h>

@class AVDepthData;
@class AVCaptureDepthDataOutputInternal;
@protocol AVCaptureDepthDataOutputDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, visionos, watchos)
@interface AVCaptureDepthDataOutput : AVCaptureOutput {
@private
    AVCaptureDepthDataOutputInternal *_internal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new;
- (void)setDelegate:(nullable id<AVCaptureDepthDataOutputDelegate>)delegate callbackQueue:(nullable dispatch_queue_t)callbackQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, nullable) id<AVCaptureDepthDataOutputDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateCallbackQueue;
@property (nonatomic) BOOL alwaysDiscardsLateDepthData;
@property (getter=isFilteringEnabled, nonatomic) BOOL filteringEnabled;
@end

API_AVAILABLE(ios(11.0), macCatalyst(14.0), tvos(17.0)) API_UNAVAILABLE(macos, watchos, visionos)
@protocol AVCaptureDepthDataOutputDelegate <NSObject>
@optional
- (void)depthDataOutput:(nonnull AVCaptureDepthDataOutput *)output didOutputDepthData:(nonnull AVDepthData *)depthData timestamp:(CMTime)timestamp connection:(nonnull AVCaptureConnection *)connection;
- (void)depthDataOutput:(nonnull AVCaptureDepthDataOutput *)output didDropDepthData:(nonnull AVDepthData *)depthData timestamp:(CMTime)timestamp connection:(nonnull AVCaptureConnection *)connection reason:(AVCaptureOutputDataDroppedReason)reason;
@end

#ifdef __cplusplus
}
#endif
