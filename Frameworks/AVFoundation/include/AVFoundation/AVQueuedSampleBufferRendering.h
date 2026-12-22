#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <CoreMedia/CMSampleBuffer.h>
#import <CoreMedia/CMSync.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVQueuedSampleBufferRenderingStatus : NSInteger;
typedef enum AVQueuedSampleBufferRenderingStatus AVQueuedSampleBufferRenderingStatus;

enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), watchos(1.0), visionos(1.0)) AVQueuedSampleBufferRenderingStatus : NSInteger {
    AVQueuedSampleBufferRenderingStatusUnknown = 0,
    AVQueuedSampleBufferRenderingStatusRendering = 1,
    AVQueuedSampleBufferRenderingStatusFailed = 2
};

API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0))
@protocol AVQueuedSampleBufferRendering <NSObject>
@property (readonly, retain) __attribute__((NSObject)) CMTimebaseRef _Nonnull timebase;
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)flush API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
@property (readonly, getter=isReadyForMoreMediaData) BOOL readyForMoreMediaData API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)stopRequestingMediaData API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
@property (readonly, nonatomic) BOOL hasSufficientMediaDataForReliablePlaybackStart API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
