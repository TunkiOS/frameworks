#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitTimeEffect : AVAudioUnit
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)audioComponentDescription;
@property (nonatomic) BOOL bypass;
@end

#ifdef __cplusplus
}
#endif
