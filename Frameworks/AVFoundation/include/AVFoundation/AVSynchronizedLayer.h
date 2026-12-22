#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <QuartzCore/CAAnimation.h>

@class AVPlayerItem;
@class AVSynchronizedLayerInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVSynchronizedLayer : CALayer {
@private
    AVSynchronizedLayerInternal *_syncLayer;
}
+ (nonnull AVSynchronizedLayer *)synchronizedLayerWithPlayerItem:(nonnull AVPlayerItem *)playerItem;
@property (retain, nonatomic, nullable) AVPlayerItem *playerItem;
@end

#ifdef __cplusplus
}
#endif
