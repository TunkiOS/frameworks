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

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlayerLayer : CALayer {
@private
    AVPlayerLayerInternal *_playerLayer;
}
+ (nonnull AVPlayerLayer *)playerLayerWithPlayer:(nullable AVPlayer *)player;
@property (retain, nonatomic, nullable) AVPlayer *player;
@property (copy) AVLayerVideoGravity _Nonnull videoGravity;
@property (readonly, getter=isReadyForDisplay, nonatomic) BOOL readyForDisplay;
@property (readonly, nonatomic) CGRect videoRect API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *pixelBufferAttributes API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (nullable CVPixelBufferRef)copyDisplayedPixelBuffer __attribute__((cf_returns_retained)) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)setCaptionPreviewProfileID:(nonnull NSString *)profileID position:(CGPoint)position text:(nullable NSString *)text API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4)) API_UNAVAILABLE(watchos);
- (void)stopShowingCaptionPreview API_AVAILABLE(macos(26.4), ios(26.4), tvos(26.4), visionos(26.4)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
