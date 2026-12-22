#pragma once
#include <os/availability.h>
#import <AVFoundation/AVSampleBufferDisplayLayer.h>
#import <AVKit/AVPictureInPictureController.h>

@class AVPictureInPictureControllerContentSource;
@class AVPictureInPicturePlaybackState;
@protocol AVPictureInPictureSampleBufferPlaybackDelegate;

@interface AVPictureInPictureController()
- (void)invalidatePlaybackState API_AVAILABLE(ios(15.0), tvos(15.0), macos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@protocol AVPictureInPictureSampleBufferPlaybackDelegate <NSObject>
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController setPlaying:(BOOL)playing __attribute__((swift_name("pictureInPictureController(_:setPlaying:)")));
- (CMTimeRange)pictureInPictureControllerTimeRangeForPlayback:(nonnull AVPictureInPictureController *)pictureInPictureController __attribute__((swift_name("pictureInPictureControllerTimeRangeForPlayback(_:)")));
- (BOOL)pictureInPictureControllerIsPlaybackPaused:(nonnull AVPictureInPictureController *)pictureInPictureController __attribute__((swift_name("pictureInPictureControllerIsPlaybackPaused(_:)")));
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController didTransitionToRenderSize:(CMVideoDimensions)newRenderSize __attribute__((swift_name("pictureInPictureController(_:didTransitionToRenderSize:)")));
- (void)pictureInPictureController:(nonnull AVPictureInPictureController *)pictureInPictureController skipByInterval:(CMTime)skipInterval completionHandler:(nonnull void (^)(void))completionHandler __attribute__((swift_name("pictureInPictureController(_:skipByInterval:completion:)")));
@optional
- (BOOL)pictureInPictureControllerShouldProhibitBackgroundAudioPlayback:(nonnull AVPictureInPictureController *)pictureInPictureController __attribute__((swift_name("pictureInPictureControllerShouldProhibitBackgroundAudioPlayback(_:)")));
@end

API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPictureInPictureControllerContentSource(AVSampleBufferDisplayLayerSupport)
- (nonnull instancetype)initWithSampleBufferDisplayLayer:(nonnull AVSampleBufferDisplayLayer *)sampleBufferDisplayLayer playbackDelegate:(nonnull id<AVPictureInPictureSampleBufferPlaybackDelegate>)playbackDelegate;
@property (readonly, nonatomic, nullable) AVSampleBufferDisplayLayer *sampleBufferDisplayLayer;
@property (readonly, nonatomic, weak, nullable) id<AVPictureInPictureSampleBufferPlaybackDelegate> sampleBufferPlaybackDelegate;
@end

#ifdef __cplusplus
}
#endif
