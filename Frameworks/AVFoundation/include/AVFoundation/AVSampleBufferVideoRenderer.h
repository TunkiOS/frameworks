#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVQueuedSampleBufferRendering.h>

@class AVVideoPerformanceMetrics;

#ifdef __cplusplus
extern "C" {
#endif

/// Sent when a sample couldn't be decoded.
extern const NSNotificationName _Nonnull AVSampleBufferVideoRendererDidFailToDecodeNotification API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The error, in that notification.
extern NSString *const _Nonnull AVSampleBufferVideoRendererDidFailToDecodeNotificationErrorKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when a flush is needed, or no more.
extern const NSNotificationName _Nonnull AVSampleBufferVideoRendererRequiresFlushToResumeDecodingDidChangeNotification API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether a flush is needed, in that notification.
extern NSString *const _Nonnull AVSampleBufferVideoRendererRequiresFlushToResumeDecodingDidChangeNotificationRequiresFlushKey API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);

/// Decodes samples with pictures and picks those to show.
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferVideoRenderer : NSObject <AVQueuedSampleBufferRendering>
/// How far it is.
@property (readonly) AVQueuedSampleBufferRenderingStatus status API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether nothing is shown until a flush.
@property (readonly) BOOL requiresFlushToResumeDecoding API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Drops the samples that wait, and the picture too if asked.
- (void)flushWithRemovalOfDisplayedImage:(BOOL)removeDisplayedImage completionHandler:(nullable void (^)(void))handler API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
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

/// Its picture for the program.
API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferVideoRenderer(AVSampleBufferVideoRendererPixelBufferOutput)
/// The picture that is shown now, or NULL. The caller releases it.
- (nullable CVPixelBufferRef)copyDisplayedPixelBuffer __attribute__((cf_returns_retained)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
@end

/// Hints that save power. They change nothing here.
API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferVideoRenderer(AVSampleBufferVideoRendererPowerOptimization)
/// Says that no sample to come is earlier than a time.
- (void)expectMinimumUpcomingSampleBufferPresentationTime:(CMTime)minimumUpcomingPresentationTime __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Says that the samples to come are in the order of their times.
- (void)expectMonotonicallyIncreasingUpcomingSampleBufferPresentationTimes __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// Says that nothing is known about the samples to come.
- (void)resetUpcomingSampleBufferPresentationTimeExpectations __attribute__((swift_private)) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
/// What plain pictures should be like.
@property (readonly, nonnull) NSDictionary<NSString *,id> *recommendedPixelBufferAttributes __attribute__((swift_private)) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
@end

/// How well it keeps up.
API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferVideoRenderer(AVSampleBufferVideoRendererVideoPerformanceMetrics)
/// Counts the pictures so far.
- (void)loadVideoPerformanceMetricsWithCompletionHandler:(nonnull void (^)(AVVideoPerformanceMetrics * _Nullable_result))completionHandler __attribute__((swift_async_name("getter:videoPerformanceMetrics()"))) API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
