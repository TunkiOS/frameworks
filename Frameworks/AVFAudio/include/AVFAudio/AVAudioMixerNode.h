#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioMixing.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Adds its inputs up. It has as many as are used.
API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioMixerNode : AVAudioNode <AVAudioMixing>
/// Makes one with its defaults.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// How loud the sum is, from 0 to 1.
@property (nonatomic) float outputVolume;
/// The first input that nothing is connected to.
@property (readonly, nonatomic) AVAudioNodeBus nextAvailableInputBus;
@end

#ifdef __cplusplus
}
#endif
