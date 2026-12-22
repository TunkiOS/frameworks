#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitEffect.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAudioUnitReverbPreset : NSInteger;
typedef enum AVAudioUnitReverbPreset AVAudioUnitReverbPreset;

/// Kinds of rooms.
enum API_AVAILABLE(macos(10.10)) AVAudioUnitReverbPreset : NSInteger {
    /// A small room.
    AVAudioUnitReverbPresetSmallRoom = 0,
    /// A room.
    AVAudioUnitReverbPresetMediumRoom = 1,
    /// A large room.
    AVAudioUnitReverbPresetLargeRoom = 2,
    /// A hall.
    AVAudioUnitReverbPresetMediumHall = 3,
    /// A large hall.
    AVAudioUnitReverbPresetLargeHall = 4,
    /// A plate of metal, as studios had them.
    AVAudioUnitReverbPresetPlate = 5,
    /// A chamber.
    AVAudioUnitReverbPresetMediumChamber = 6,
    /// A large chamber.
    AVAudioUnitReverbPresetLargeChamber = 7,
    /// A cathedral.
    AVAudioUnitReverbPresetCathedral = 8,
    /// Another large room.
    AVAudioUnitReverbPresetLargeRoom2 = 9,
    /// Another hall.
    AVAudioUnitReverbPresetMediumHall2 = 10,
    /// A third hall.
    AVAudioUnitReverbPresetMediumHall3 = 11,
    /// Another large hall.
    AVAudioUnitReverbPresetLargeHall2 = 12,
    /// Outside.
    AVAudioUnitReverbPresetOutdoorGeneral API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) = 24
};

/// The echo of a room.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitReverb : AVAudioUnitEffect
/// Chooses a kind of room.
- (void)loadFactoryPreset:(AVAudioUnitReverbPreset)preset;
/// How much of what comes out is the effect, in percent; the rest is what came in.
@property (nonatomic) float wetDryMix;
@end

#ifdef __cplusplus
}
#endif
