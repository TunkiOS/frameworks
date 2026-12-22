#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitTimeEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Changes the speed and the pitch together, like a tape.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitVarispeed : AVAudioUnitTimeEffect
/// How fast it goes; 1 is as usual.
@property (nonatomic) float rate;
@end

#ifdef __cplusplus
}
#endif
