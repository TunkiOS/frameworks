#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioUnitDistortionPreset : NSInteger;
typedef enum AVAudioUnitDistortionPreset AVAudioUnitDistortionPreset;

/// Ways to distort.
enum API_AVAILABLE(macos(10.10)) AVAudioUnitDistortionPreset : NSInteger {
    /// Drums: bit brush.
    AVAudioUnitDistortionPresetDrumsBitBrush = 0,
    /// Drums: buffer beats.
    AVAudioUnitDistortionPresetDrumsBufferBeats = 1,
    /// Drums: lo fi.
    AVAudioUnitDistortionPresetDrumsLoFi = 2,
    /// Multi: broken speaker.
    AVAudioUnitDistortionPresetMultiBrokenSpeaker = 3,
    /// Multi: cellphone concert.
    AVAudioUnitDistortionPresetMultiCellphoneConcert = 4,
    /// Multi: decimated 1.
    AVAudioUnitDistortionPresetMultiDecimated1 = 5,
    /// Multi: decimated 2.
    AVAudioUnitDistortionPresetMultiDecimated2 = 6,
    /// Multi: decimated 3.
    AVAudioUnitDistortionPresetMultiDecimated3 = 7,
    /// Multi: decimated 4.
    AVAudioUnitDistortionPresetMultiDecimated4 = 8,
    /// Multi: distorted funk.
    AVAudioUnitDistortionPresetMultiDistortedFunk = 9,
    /// Multi: distorted cubed.
    AVAudioUnitDistortionPresetMultiDistortedCubed = 10,
    /// Multi: distorted squared.
    AVAudioUnitDistortionPresetMultiDistortedSquared = 11,
    /// Multi: echo 1.
    AVAudioUnitDistortionPresetMultiEcho1 = 12,
    /// Multi: echo 2.
    AVAudioUnitDistortionPresetMultiEcho2 = 13,
    /// Multi: echo tight 1.
    AVAudioUnitDistortionPresetMultiEchoTight1 = 14,
    /// Multi: echo tight 2.
    AVAudioUnitDistortionPresetMultiEchoTight2 = 15,
    /// Multi: everything is broken.
    AVAudioUnitDistortionPresetMultiEverythingIsBroken = 16,
    /// Speech: alien chatter.
    AVAudioUnitDistortionPresetSpeechAlienChatter = 17,
    /// Speech: cosmic interference.
    AVAudioUnitDistortionPresetSpeechCosmicInterference = 18,
    /// Speech: golden pi.
    AVAudioUnitDistortionPresetSpeechGoldenPi = 19,
    /// Speech: radio tower.
    AVAudioUnitDistortionPresetSpeechRadioTower = 20,
    /// Speech: waves.
    AVAudioUnitDistortionPresetSpeechWaves = 21
};

/// Distorts, in several steps.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitDistortion : AVAudioUnitEffect
/// Chooses one of the ways, with its gain and mix.
- (void)loadFactoryPreset:(AVAudioUnitDistortionPreset)preset;
/// How many decibels louder the sound is made before.
@property (nonatomic) float preGain;
/// How much of what comes out is the effect, in percent; the rest is what came in.
@property (nonatomic) float wetDryMix;
@end

#ifdef __cplusplus
}
#endif
