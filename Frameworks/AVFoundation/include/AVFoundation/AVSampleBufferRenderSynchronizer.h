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

extern const NSNotificationName _Nonnull AVSampleBufferRenderSynchronizerRateDidChangeNotification API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface AVSampleBufferRenderSynchronizer : NSObject {
@private
    AVSampleBufferRenderSynchronizerInternal *_synchronizerInternal;
}
@property (readonly, retain) __attribute__((NSObject)) CMTimebaseRef _Nonnull timebase;
@property (readwrite, nonatomic) float rate;
- (CMTime)currentTime API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
- (void)setRate:(float)rate time:(CMTime)time;
- (void)setRate:(float)rate time:(CMTime)time atHostTime:(CMTime)hostTime API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0));
@property (nonatomic) BOOL delaysRateChangeUntilHasSufficientMediaData API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

@interface AVSampleBufferRenderSynchronizer(AVSampleBufferRenderSynchronizerRendererManagement)
@property (readonly, atomic) NSArray<__kindof id<AVQueuedSampleBufferRendering>> * _Nonnull renderers API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)addRenderer:(nonnull id<AVQueuedSampleBufferRendering>)renderer;
- (void)removeRenderer:(nonnull id<AVQueuedSampleBufferRendering>)renderer atTime:(CMTime)time completionHandler:(nullable void (^)(BOOL))completionHandler;
@end

@interface AVSampleBufferRenderSynchronizer(AVSampleBufferRenderSynchronizerTimeObservation)
- (nonnull id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(CMTime))block;
- (nonnull id)addBoundaryTimeObserverForTimes:(nonnull NSArray<NSValue *> *)times queue:(nullable dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block;
- (void)removeTimeObserver:(nonnull id)observer;
@end

API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AVSampleBufferRenderSynchronizer(AVSampleBufferRenderSynchronizerSpatialAudioExperience)
@property (copy, nonatomic) CASpatialAudioExperience *intendedSpatialAudioExperience __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
