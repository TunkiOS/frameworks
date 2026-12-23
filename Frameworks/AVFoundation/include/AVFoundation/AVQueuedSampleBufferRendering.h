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

/// Whether samples can be played.
enum API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), watchos(1.0), visionos(1.0)) AVQueuedSampleBufferRenderingStatus : NSInteger {
    /// There were none yet.
    AVQueuedSampleBufferRenderingStatusUnknown = 0,
    /// They can.
    AVQueuedSampleBufferRenderingStatusRendering = 1,
    /// One couldn't be decoded. A flush starts again.
    AVQueuedSampleBufferRenderingStatusFailed = 2
};

/// Plays samples that the program gives.
API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0))
@protocol AVQueuedSampleBufferRendering <NSObject>
/// The clock it follows. Read only.
@property (readonly, retain) __attribute__((NSObject)) CMTimebaseRef _Nonnull timebase;
/// Adds a sample to be heard or shown at its time.
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Drops the samples that wait.
- (void)flush API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Whether there is room for more samples. Can be observed for a writer.
@property (readonly, getter=isReadyForMoreMediaData) BOOL readyForMoreMediaData API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
/// Calls a block on a queue whenever there is room for more samples. It adds samples as long as there is room.
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Stops the calls for more samples.
- (void)stopRequestingMediaData API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Whether there are enough samples to start without a gap.
@property (readonly, nonatomic) BOOL hasSufficientMediaDataForReliablePlaybackStart API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
