#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnit.h>
#import <AVFAudio/AVAudioMixing.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A unit that makes sound by itself.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitGenerator : AVAudioUnit <AVAudioMixing>
/// Makes the unit that a description stands for.
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)audioComponentDescription;
/// Whether sound goes through unchanged.
@property (nonatomic) BOOL bypass;
@end

#ifdef __cplusplus
}
#endif
