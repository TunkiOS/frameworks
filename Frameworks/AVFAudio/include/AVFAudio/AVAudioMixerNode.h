#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioNode.h>
#import <AVFAudio/AVAudioMixing.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), watchos(2.0), tvos(9.0))
@interface AVAudioMixerNode : AVAudioNode <AVAudioMixing>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (nonatomic) float outputVolume;
@property (readonly, nonatomic) AVAudioNodeBus nextAvailableInputBus;
@end

#ifdef __cplusplus
}
#endif
