#pragma once
#include <os/availability.h>
#import <AVFoundation/AVPlaybackCoordinator.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos)
@interface AVPlaybackCoordinationMedium : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init;
@property (readonly, nonatomic) NSArray<AVPlayerPlaybackCoordinator *> * _Nonnull connectedPlaybackCoordinators;
@end

#ifdef __cplusplus
}
#endif
