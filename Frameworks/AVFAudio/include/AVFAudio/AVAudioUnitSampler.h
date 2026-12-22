#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnitMIDIInstrument.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitSampler : AVAudioUnitMIDIInstrument
- (BOOL)loadSoundBankInstrumentAtURL:(nonnull NSURL *)bankURL program:(uint8_t)program bankMSB:(uint8_t)bankMSB bankLSB:(uint8_t)bankLSB error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)loadInstrumentAtURL:(nonnull NSURL *)instrumentURL error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)loadAudioFilesAtURLs:(nonnull NSArray<NSURL *> *)audioFiles error:(NSError * _Nullable * _Nullable)outError;
@property (nonatomic) float stereoPan;
@property (nonatomic) float overallGain API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) float masterGain API_DEPRECATED("No longer supported.", ios(8.0, 15.0), macos(10.10, 12.0), tvos(9.0, 15.0));
@property (nonatomic) float globalTuning;
@end

#ifdef __cplusplus
}
#endif
