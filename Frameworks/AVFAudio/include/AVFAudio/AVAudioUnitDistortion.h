#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioUnitDistortionPreset : NSInteger;
typedef enum AVAudioUnitDistortionPreset AVAudioUnitDistortionPreset;

enum API_AVAILABLE(macos(10.10)) AVAudioUnitDistortionPreset : NSInteger {
    AVAudioUnitDistortionPresetDrumsBitBrush = 0,
    AVAudioUnitDistortionPresetDrumsBufferBeats = 1,
    AVAudioUnitDistortionPresetDrumsLoFi = 2,
    AVAudioUnitDistortionPresetMultiBrokenSpeaker = 3,
    AVAudioUnitDistortionPresetMultiCellphoneConcert = 4,
    AVAudioUnitDistortionPresetMultiDecimated1 = 5,
    AVAudioUnitDistortionPresetMultiDecimated2 = 6,
    AVAudioUnitDistortionPresetMultiDecimated3 = 7,
    AVAudioUnitDistortionPresetMultiDecimated4 = 8,
    AVAudioUnitDistortionPresetMultiDistortedFunk = 9,
    AVAudioUnitDistortionPresetMultiDistortedCubed = 10,
    AVAudioUnitDistortionPresetMultiDistortedSquared = 11,
    AVAudioUnitDistortionPresetMultiEcho1 = 12,
    AVAudioUnitDistortionPresetMultiEcho2 = 13,
    AVAudioUnitDistortionPresetMultiEchoTight1 = 14,
    AVAudioUnitDistortionPresetMultiEchoTight2 = 15,
    AVAudioUnitDistortionPresetMultiEverythingIsBroken = 16,
    AVAudioUnitDistortionPresetSpeechAlienChatter = 17,
    AVAudioUnitDistortionPresetSpeechCosmicInterference = 18,
    AVAudioUnitDistortionPresetSpeechGoldenPi = 19,
    AVAudioUnitDistortionPresetSpeechRadioTower = 20,
    AVAudioUnitDistortionPresetSpeechWaves = 21
};

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitDistortion : AVAudioUnitEffect
- (void)loadFactoryPreset:(AVAudioUnitDistortionPreset)preset;
@property (nonatomic) float preGain;
@property (nonatomic) float wetDryMix;
@end

#ifdef __cplusplus
}
#endif
