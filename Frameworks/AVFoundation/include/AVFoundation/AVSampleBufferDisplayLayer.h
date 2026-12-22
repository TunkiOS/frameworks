#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAnimation.h>
#import <AVFoundation/AVQueuedSampleBufferRendering.h>
#import <QuartzCore/CoreAnimation.h>
#import <CoreMedia/CMSync.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVSampleBufferDisplayLayerInternal;
@class AVSampleBufferVideoRenderer;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const AVSampleBufferDisplayLayerFailedToDecodeNotification API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVSampleBufferDisplayLayerFailedToDecodeNotificationErrorKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const NSNotificationName AVSampleBufferDisplayLayerRequiresFlushToResumeDecodingDidChangeNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern const NSNotificationName _Nonnull AVSampleBufferDisplayLayerOutputObscuredDueToInsufficientExternalProtectionDidChangeNotification API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0));
extern const NSNotificationName AVSampleBufferDisplayLayerReadyForDisplayDidChangeNotification API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);

__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer : CALayer
@property (retain, nullable) __attribute__((NSObject)) CMTimebaseRef controlTimebase;
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
@property (readonly, getter=isReadyForDisplay, nonatomic) BOOL readyForDisplay API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(8.0), macos(10.8), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerQueueManagement) <AVQueuedSampleBufferRendering>
@property (readonly, retain) __attribute__((NSObject)) CMTimebaseRef timebase API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.8, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) AVQueuedSampleBufferRenderingStatus status API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) NSError *error API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
- (void)flush API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
- (void)flushAndRemoveImage API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL requiresFlushToResumeDecoding API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), tvos(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isReadyForMoreMediaData) BOOL readyForMoreMediaData API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.8, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
- (void)stopRequestingMediaData API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
@property (readonly, nonatomic) BOOL hasSufficientMediaDataForReliablePlaybackStart API_DEPRECATED("No longer supported.", ios(14.5, 18.0), macos(11.3, 15.0), tvos(14.5, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerImageProtection)
@property (nonatomic) BOOL preventsCapture API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerVideoDisplaySleepPrevention)
@property (nonatomic) BOOL preventsDisplaySleepDuringVideoPlayback API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
@end

API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerAutomaticBackgroundPrevention)
@property (nonatomic) BOOL preventsAutomaticBackgroundingDuringVideoPlayback API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(ProtectedContent)
@property (readonly, nonatomic) BOOL outputObscuredDueToInsufficientExternalProtection API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerRenderer)
@property (readonly, nonatomic) AVSampleBufferVideoRenderer *sampleBufferRenderer API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
