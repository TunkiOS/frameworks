#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreFoundation/CFDate.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A begin time that stands for 0, which an animation would take for now.
extern const CFTimeInterval AVCoreAnimationBeginTimeAtZero API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How a picture fits a layer of another shape.
typedef NSString *AVLayerVideoGravity __attribute__((swift_wrapper(enum)));
/// All of it is seen, with empty edges.
extern const AVLayerVideoGravity _Nonnull AVLayerVideoGravityResizeAspect API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The layer is filled, and some of the picture is cut off.
extern const AVLayerVideoGravity _Nonnull AVLayerVideoGravityResizeAspectFill API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// It is stretched.
extern const AVLayerVideoGravity _Nonnull AVLayerVideoGravityResize API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
