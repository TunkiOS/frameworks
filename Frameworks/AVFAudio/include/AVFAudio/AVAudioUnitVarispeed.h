#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitTimeEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitVarispeed : AVAudioUnitTimeEffect
@property (nonatomic) float rate;
@end

#ifdef __cplusplus
}
#endif
