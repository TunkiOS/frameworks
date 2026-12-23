#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAnimation.h>
#import <CoreVideo/CVPixelBuffer.h>
#import <QuartzCore/CoreAnimation.h>

@class AVPlayer;
@class AVPlayerLayerInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// A layer that shows the pictures of a player.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerLayer : CALayer {
@private
    AVPlayerLayerInternal *_playerLayer;
}
/// One for a player, or for none yet.
+ (nonnull AVPlayerLayer *)playerLayerWithPlayer:(nullable AVPlayer *)player;
/// The player.
@property (retain, nonatomic, nullable) AVPlayer *player;
/// How a picture fits the layer, if they have different shapes.
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
/// Whether there is a picture to show. Can be observed.
@property (readonly, getter=isReadyForDisplay, nonatomic) BOOL readyForDisplay;
/// Where the picture is in the layer.
@property (readonly, nonatomic) CGRect videoRect API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What the pictures should be like. Used for the copies it gives.
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *pixelBufferAttributes API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The picture that is shown now, or NULL. The caller releases it.
- (nullable CVPixelBufferRef)copyDisplayedPixelBuffer __attribute__((cf_returns_retained)) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Shows how captions would look. Does nothing, as none are drawn here.
- (void)setCaptionPreviewProfileID:(nonnull NSString *)profileID position:(CGPoint)position text:(nullable NSString *)text API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4)) API_UNAVAILABLE(watchos);
/// Ends that.
- (void)stopShowingCaptionPreview API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
