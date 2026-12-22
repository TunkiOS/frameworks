#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioUnitReverbPreset : NSInteger;
typedef enum AVAudioUnitReverbPreset AVAudioUnitReverbPreset;

enum API_AVAILABLE(macos(10.10)) AVAudioUnitReverbPreset : NSInteger {
    AVAudioUnitReverbPresetSmallRoom = 0,
    AVAudioUnitReverbPresetMediumRoom = 1,
    AVAudioUnitReverbPresetLargeRoom = 2,
    AVAudioUnitReverbPresetMediumHall = 3,
    AVAudioUnitReverbPresetLargeHall = 4,
    AVAudioUnitReverbPresetPlate = 5,
    AVAudioUnitReverbPresetMediumChamber = 6,
    AVAudioUnitReverbPresetLargeChamber = 7,
    AVAudioUnitReverbPresetCathedral = 8,
    AVAudioUnitReverbPresetLargeRoom2 = 9,
    AVAudioUnitReverbPresetMediumHall2 = 10,
    AVAudioUnitReverbPresetMediumHall3 = 11,
    AVAudioUnitReverbPresetLargeHall2 = 12,
    AVAudioUnitReverbPresetOutdoorGeneral API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) = 24
};

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitReverb : AVAudioUnitEffect
- (void)loadFactoryPreset:(AVAudioUnitReverbPreset)preset;
@property (nonatomic) float wetDryMix;
@end

#ifdef __cplusplus
}
#endif
