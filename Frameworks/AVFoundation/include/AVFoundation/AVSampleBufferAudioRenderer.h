#pragma once
#include <os/availability.h>
#import <AVFoundation/AVQueuedSampleBufferRendering.h>
#import <AVFoundation/AVAudioProcessingSettings.h>

@class AVSampleBufferAudioRendererInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Plays samples with sound, coded or plain.
API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0))
@interface AVSampleBufferAudioRenderer : NSObject <AVQueuedSampleBufferRendering> {
@private
    AVSampleBufferAudioRendererInternal *_audioRendererInternal;
}
/// How far it is.
@property (readonly, nonatomic) AVQueuedSampleBufferRenderingStatus status API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nonatomic, nullable) NSError *error API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
/// The device it is heard on, or nil. Kept, but there is one loudspeaker here.
@property (copy, nonatomic, nullable) NSString *audioOutputDeviceUniqueID API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// How the pitch is kept when the rate isn't 1. Kept, but the pitch follows the rate here.
@property (copy, nonatomic) AVAudioTimePitchAlgorithm _Nonnull audioTimePitchAlgorithm;
/// Which sound may be made spatial. Kept, but nothing here does it.
@property (assign, nonatomic) AVAudioSpatializationFormats allowedAudioSpatializationFormats API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos);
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

/// How loud it is.
@interface AVSampleBufferAudioRenderer(AVSampleBufferAudioRendererVolumeControl)
/// How loud it is, from 0 to 1.
@property (nonatomic) float volume;
/// Whether it is silent, whatever its volume.
@property (getter=isMuted, nonatomic) BOOL muted;
@end

/// Sent when samples had to be dropped and have to be given again.
extern const NSNotificationName _Nonnull AVSampleBufferAudioRendererWasFlushedAutomaticallyNotification API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
/// Sent when the sound goes to another device.
extern const NSNotificationName _Nonnull AVSampleBufferAudioRendererOutputConfigurationDidChangeNotification API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The time of the first sample that was dropped, in the notification.
extern NSString *const _Nonnull AVSampleBufferAudioRendererFlushTimeKey API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));

/// Changing what waits.
@interface AVSampleBufferAudioRenderer(AVSampleBufferAudioRendererQueueManagement)
/// Drops the samples from a time on, and says whether it could.
- (void)flushFromSourceTime:(CMTime)time completionHandler:(nonnull void (^)(BOOL))completionHandler API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(4.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
