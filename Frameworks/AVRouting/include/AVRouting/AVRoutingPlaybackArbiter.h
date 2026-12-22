#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVRouting/AVRoutingDefines.h>

@protocol AVRoutingPlaybackParticipant;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos, macos)
@interface AVRoutingPlaybackArbiter : NSObject
+ (nonnull AVRoutingPlaybackArbiter *)sharedRoutingPlaybackArbiter API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos, macos);
@property (nonatomic, weak, nullable) id<AVRoutingPlaybackParticipant> preferredParticipantForNonMixableAudioRoutes API_AVAILABLE(ios(27.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, visionos);
@property (nonatomic, weak, nullable) id<AVRoutingPlaybackParticipant> preferredParticipantForExternalPlayback API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, visionos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(macos, watchos, visionos)
@protocol AVRoutingPlaybackParticipant
@end

#ifdef __cplusplus
}
#endif
