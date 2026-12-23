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

/// Sent when a sample couldn't be decoded.
extern NSString *const _Nonnull AVSampleBufferDisplayLayerFailedToDecodeNotification API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The error, in that notification.
extern NSString *const _Nonnull AVSampleBufferDisplayLayerFailedToDecodeNotificationErrorKey API_AVAILABLE(macos(10.10), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when a flush is needed, or no more.
extern const NSNotificationName _Nonnull AVSampleBufferDisplayLayerRequiresFlushToResumeDecodingDidChangeNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when the picture is hidden from a display that isn't protected, or no more.
extern const NSNotificationName _Nonnull AVSampleBufferDisplayLayerOutputObscuredDueToInsufficientExternalProtectionDidChangeNotification API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0));
/// Sent when there is a picture to show, or none any more.
extern const NSNotificationName _Nonnull AVSampleBufferDisplayLayerReadyForDisplayDidChangeNotification API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);

/// A layer that shows samples with pictures, coded or plain.
__attribute__((swift_attr("@MainActor"))) API_AVAILABLE(macos(10.8), ios(8.0), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer : CALayer
/// The clock it follows. NULL follows that of the host. Can't be set once a synchronizer has it.
@property (retain, nullable) __attribute__((NSObject)) CMTimebaseRef controlTimebase;
/// How a picture fits the layer, if they have different shapes.
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
/// Whether there is a picture to show. Can be observed.
@property (readonly, getter=isReadyForDisplay, nonatomic) BOOL readyForDisplay API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
@end

/// The samples that wait.
API_AVAILABLE(ios(8.0), macos(10.8), tvos(10.2), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerQueueManagement) <AVQueuedSampleBufferRendering>
/// The clock it follows. Read only.
@property (readonly, retain, nonnull) __attribute__((NSObject)) CMTimebaseRef timebase API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.8, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// How far it is.
@property (readonly, nonatomic) AVQueuedSampleBufferRenderingStatus status API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nonatomic, nullable) NSError *error API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Adds a sample to be heard or shown at its time.
- (void)enqueueSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
/// Drops the samples that wait.
- (void)flush API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
/// Drops the samples that wait, and shows nothing.
- (void)flushAndRemoveImage API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Whether nothing is shown until a flush.
@property (readonly, nonatomic) BOOL requiresFlushToResumeDecoding API_DEPRECATED("No longer supported.", ios(14.0, 18.0), macos(11.0, 15.0), tvos(14.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Whether there is room for more samples. Can be observed for a writer.
@property (readonly, getter=isReadyForMoreMediaData) BOOL readyForMoreMediaData API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.8, 15.0), tvos(10.2, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Calls a block on a queue whenever there is room for more samples. It adds samples as long as there is room.
- (void)requestMediaDataWhenReadyOnQueue:(nonnull dispatch_queue_t)queue usingBlock:(nonnull void (^)(void))block API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
/// Stops the calls for more samples.
- (void)stopRequestingMediaData API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(8.0, 18.0), tvos(10.2, 18.0), visionos(1.0, 2.0));
/// Whether there are enough samples to start without a gap.
@property (readonly, nonatomic) BOOL hasSufficientMediaDataForReliablePlaybackStart API_DEPRECATED("No longer supported.", ios(14.5, 18.0), macos(11.3, 15.0), tvos(14.5, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

/// Who may see it.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerImageProtection)
/// Whether recordings of the screen leave it out. Kept, but it has no effect here.
@property (nonatomic) BOOL preventsCapture API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Keeping the display on.
API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos, visionos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerVideoDisplaySleepPrevention)
/// Whether the display stays on while pictures play. Kept, but it has no effect here.
@property (nonatomic) BOOL preventsDisplaySleepDuringVideoPlayback API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Not offered on a Mac.
API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, macos, tvos, watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerAutomaticBackgroundPrevention)
/// Whether the program stays in front while pictures play. Not offered on a Mac.
@property (nonatomic) BOOL preventsAutomaticBackgroundingDuringVideoPlayback API_AVAILABLE(visionos(1.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

/// Protected media.
API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(ProtectedContent)
/// Whether the picture is hidden from a display that isn't protected. Never here.
@property (readonly, nonatomic) BOOL outputObscuredDueToInsufficientExternalProtection API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// The object that does the work.
API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSampleBufferDisplayLayer(AVSampleBufferDisplayLayerRenderer)
/// What decodes the samples and picks those to show. It can be used on any thread.
@property (readonly, nonatomic, nonnull) AVSampleBufferVideoRenderer *sampleBufferRenderer API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
