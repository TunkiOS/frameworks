#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An echo.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitDelay : AVAudioUnitEffect
/// The seconds until it comes.
@property (nonatomic) NSTimeInterval delayTime;
/// How much of it comes again, in percent.
@property (nonatomic) float feedback;
/// The frequency above which it gets dull, in hertz.
@property (nonatomic) float lowPassCutoff;
/// How much of what comes out is the effect, in percent; the rest is what came in.
@property (nonatomic) float wetDryMix;
@end

#ifdef __cplusplus
}
#endif
