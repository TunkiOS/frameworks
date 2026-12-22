#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitTimeEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Changes the speed and the pitch of a sound, each by itself.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitTimePitch : AVAudioUnitTimeEffect
/// How fast it goes; 1 is as usual.
@property (nonatomic) float rate;
/// How much higher it is, in cents.
@property (nonatomic) float pitch;
/// How many pieces of the sound are heard at once.
@property (nonatomic) float overlap;
@end

#ifdef __cplusplus
}
#endif
