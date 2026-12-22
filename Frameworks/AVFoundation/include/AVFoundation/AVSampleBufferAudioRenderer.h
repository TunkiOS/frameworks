#pragma once
#include <os/availability.h>
#import <AVFoundation/AVQueuedSampleBufferRendering.h>
#import <AVFoundation/AVAudioProcessingSettings.h>

@class AVSampleBufferAudioRendererInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface AVSampleBufferAudioRenderer : NSObject <AVQueuedSampleBufferRendering> {
@private
    AVSampleBufferAudioRendererInternal *_audioRendererInternal;
}
@property (readonly, nonatomic) AVQueuedSampleBufferRenderingStatus status API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSError *error API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
@property (copy, nonatomic, nullable) NSString *audioOutputDeviceUniqueID API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property (copy, nonatomic) AVAudioTimePitchAlgorithm _Nonnull audioTimePitchAlgorithm;
@property (assign, nonatomic) AVAudioSpatializationFormats allowedAudioSpatializationFormats API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)flush API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
@property (readonly, getter=isReadyForMoreMediaData) BOOL readyForMoreMediaData API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
- (void)stopRequestingMediaData API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
@property (readonly, nonatomic) BOOL hasSufficientMediaDataForReliablePlaybackStart API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@end

@interface AVSampleBufferAudioRenderer(AVSampleBufferAudioRendererVolumeControl)
@property (nonatomic) float volume;
@property (getter=isMuted, nonatomic) BOOL muted;
@end

extern const NSNotificationName _Nonnull AVSampleBufferAudioRendererWasFlushedAutomaticallyNotification API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
extern const NSNotificationName _Nonnull AVSampleBufferAudioRendererOutputConfigurationDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern NSString *const _Nonnull AVSampleBufferAudioRendererFlushTimeKey API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));

@interface AVSampleBufferAudioRenderer(AVSampleBufferAudioRendererQueueManagement)
- (void)flushFromSourceTime:(CMTime)time completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
