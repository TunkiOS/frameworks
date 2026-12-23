#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMSync.h>

@protocol AVQueuedSampleBufferRendering;
@class AVSampleBufferRenderSynchronizerInternal;
@class CASpatialAudioExperience;
@class AVSampleBufferRenderSynchronizer;

#ifdef __cplusplus
extern "C" {
#endif

/// Sent when the rate of a synchronizer changes.
extern const NSNotificationName _Nonnull AVSampleBufferRenderSynchronizerRateDidChangeNotification API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));

/// One clock for several renderers.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface AVSampleBufferRenderSynchronizer : NSObject {
@private
    AVSampleBufferRenderSynchronizerInternal *_synchronizerInternal;
}
/// The clock it follows. Read only.
@property (readonly, retain) __attribute__((NSObject)) CMTimebaseRef _Nonnull timebase;
/// How fast the clock runs. 0 stands.
@property (readwrite, nonatomic) float rate;
/// The time of the clock.
- (CMTime)currentTime API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
/// Sets the time and the rate at once.
- (void)setRate:(float)rate time:(CMTime)time;
/// Sets the time, and the rate from a time of the host's clock on.
- (void)setRate:(float)rate time:(CMTime)time atHostTime:(CMTime)hostTime API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0));
/// Whether the clock waits until the renderers have enough. Kept, but it always starts at once here.
@property (nonatomic) BOOL delaysRateChangeUntilHasSufficientMediaData API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

/// The renderers.
@interface AVSampleBufferRenderSynchronizer(AVSampleBufferRenderSynchronizerRendererManagement)
/// Those that follow the clock.
@property (readonly, atomic) NSArray<__kindof id<AVQueuedSampleBufferRendering>> * _Nonnull renderers API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
/// Lets a renderer follow the clock. One that already follows one throws.
- (void)addRenderer:(nonnull id<AVQueuedSampleBufferRendering>)renderer;
/// Lets it follow no more from a time on, and says whether it did.
- (void)removeRenderer:(nonnull id<AVQueuedSampleBufferRendering>)renderer atTime:(CMTime)time completionHandler:(nullable void (^)(BOOL))completionHandler;
@end

/// Being told the time.
@interface AVSampleBufferRenderSynchronizer(AVSampleBufferRenderSynchronizerTimeObservation)
/// Calls a block at every interval while the time goes on, and when it jumps. The result has to be kept and given to
/// removeTimeObserver:.
- (nonnull id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block;
/// Calls a block when one of some times is passed. The result has to be kept and given to removeTimeObserver:.
- (nonnull id)addBoundaryTimeObserverForTimes:(nonnull NSArray<NSValue *> *)times queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block;
/// Ends what one of the methods for observers began.
- (void)removeTimeObserver:(nonnull id)observer;
@end

/// Spatial sound.
API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AVSampleBufferRenderSynchronizer(AVSampleBufferRenderSynchronizerSpatialAudioExperience)
/// What spatial sound should be like. Not offered here.
@property (copy, nonatomic, nonnull) CASpatialAudioExperience *intendedSpatialAudioExperience __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
