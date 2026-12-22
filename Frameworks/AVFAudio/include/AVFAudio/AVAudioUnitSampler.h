#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitMIDIInstrument.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An instrument that plays recorded notes, or a plain tone if it has none.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitSampler : AVAudioUnitMIDIInstrument
/// Loads an instrument of a sound bank. It fails, as such files aren't read here.
- (BOOL)loadSoundBankInstrumentAtURL:(nonnull NSURL *)bankURL program:(uint8_t)program bankMSB:(uint8_t)bankMSB bankLSB:(uint8_t)bankLSB error:(NSError * _Nullable * _Nullable)outError;
/// Loads an instrument from a file. It fails unless that is a sound.
- (BOOL)loadInstrumentAtURL:(nonnull NSURL *)instrumentURL error:(NSError * _Nullable * _Nullable)outError;
/// Loads sounds, one for each key or for all.
- (BOOL)loadAudioFilesAtURLs:(nonnull NSArray<NSURL *> *)audioFiles error:(NSError * _Nullable * _Nullable)outError;
/// From -100, all left, to 100, all right.
@property (nonatomic) float stereoPan;
/// How much louder it is made, in decibels.
@property (nonatomic) float overallGain API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The same, under its older name.
@property (nonatomic) float masterGain API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0));
/// How far it is tuned from the usual pitch, in cents.
@property (nonatomic) float globalTuning;
@end

#ifdef __cplusplus
}
#endif
