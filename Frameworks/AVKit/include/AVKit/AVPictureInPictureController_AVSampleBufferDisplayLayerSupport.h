#pragma once
#include <os/availability.h>
#import <AVFoundation/AVSampleBufferDisplayLayer.h>
#import <AVKit/AVPictureInPictureController.h>

@class AVPictureInPictureControllerContentSource;
@class AVPictureInPicturePlaybackState;
@protocol AVPictureInPictureSampleBufferPlaybackDelegate;

/// Content that isn't a player's.
@interface AVPictureInPictureController()
/// Says that what the delegate answered has changed.
- (void)invalidatePlaybackState API_AVAILABLE(ios(15.0), tvos(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
extern "C" {
#endif

/// What plays the samples, and is told what the user does.
API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVPictureInPictureSampleBufferPlaybackDelegate <NSObject>
/// The user starts or pauses it.
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController setPlaying:(BOOL)playing __attribute__((swift_name("pictureInPictureController(_:setPlaying:)")));
/// The times that can be played.
- (CMTimeRange)pictureInPictureControllerTimeRangeForPlayback:(nonnull AVPictureInPictureController *)pictureInPictureController __attribute__((swift_name("pictureInPictureControllerTimeRangeForPlayback(_:)")));
/// Whether it is paused.
- (BOOL)pictureInPictureControllerIsPlaybackPaused:(nonnull AVPictureInPictureController *)pictureInPictureController __attribute__((swift_name("pictureInPictureControllerIsPlaybackPaused(_:)")));
/// The window has another size.
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController didTransitionToRenderSize:(CMVideoDimensions)newRenderSize __attribute__((swift_name("pictureInPictureController(_:didTransitionToRenderSize:)")));
/// The user skips; the block says that it is done.
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController skipByInterval:(CMTime)skipInterval completionHandler:(nonnull void (^)(void))completionHandler __attribute__((swift_name("pictureInPictureController(_:skipByInterval:completion:)")));
@optional
/// Whether it is silent in the background.
- (BOOL)pictureInPictureControllerShouldProhibitBackgroundAudioPlayback:(nonnull AVPictureInPictureController *)pictureInPictureController __attribute__((swift_name("pictureInPictureControllerShouldProhibitBackgroundAudioPlayback(_:)")));
@end

/// Layers that show samples.
API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPictureInPictureControllerContentSource(AVSampleBufferDisplayLayerSupport)
/// Makes a source from a layer that shows samples and what plays them.
- (nonnull instancetype)initWithSampleBufferDisplayLayer:(nonnull AVSampleBufferDisplayLayer *)sampleBufferDisplayLayer playbackDelegate:(nonnull id<AVPictureInPictureSampleBufferPlaybackDelegate>)playbackDelegate;
/// The layer.
@property (readonly, nonatomic, nullable) AVSampleBufferDisplayLayer *sampleBufferDisplayLayer;
/// What plays the samples.
@property (readonly, nonatomic, weak, nullable) id<AVPictureInPictureSampleBufferPlaybackDelegate> sampleBufferPlaybackDelegate;
@end

#ifdef __cplusplus
}
#endif
