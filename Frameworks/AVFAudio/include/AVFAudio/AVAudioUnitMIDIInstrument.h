#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioUnit.h>
#import <AVFAudio/AVAudioMixing.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A unit that makes sound from MIDI events.
API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface AVAudioUnitMIDIInstrument : AVAudioUnit <AVAudioMixing>
/// Makes the unit that a description stands for.
- (nonnull instancetype)initWithAudioComponentDescription:(AudioComponentDescription)description;
/// Strikes a key.
- (void)startNote:(uint8_t)note withVelocity:(uint8_t)velocity onChannel:(uint8_t)channel;
/// Lets go of a key.
- (void)stopNote:(uint8_t)note onChannel:(uint8_t)channel;
/// Moves a controller, such as a pedal.
- (void)sendController:(uint8_t)controller withValue:(uint8_t)value onChannel:(uint8_t)channel;
/// Bends the pitch; 8192 is the middle.
- (void)sendPitchBend:(uint16_t)pitchbend onChannel:(uint8_t)channel;
/// Says how hard all keys are pressed.
- (void)sendPressure:(uint8_t)pressure onChannel:(uint8_t)channel;
/// Says how hard one key is pressed.
- (void)sendPressureForKey:(uint8_t)key withValue:(uint8_t)value onChannel:(uint8_t)channel;
/// Chooses a sound.
- (void)sendProgramChange:(uint8_t)program onChannel:(uint8_t)channel;
/// Chooses a sound of a bank.
- (void)sendProgramChange:(uint8_t)program bankMSB:(uint8_t)bankMSB bankLSB:(uint8_t)bankLSB onChannel:(uint8_t)channel;
/// Sends a message of three bytes.
- (void)sendMIDIEvent:(uint8_t)midiStatus data1:(uint8_t)data1 data2:(uint8_t)data2;
/// Sends a message of two bytes.
- (void)sendMIDIEvent:(uint8_t)midiStatus data1:(uint8_t)data1;
/// Sends a message for a certain device.
- (void)sendMIDISysExEvent:(nonnull NSData *)midiData;
/// Sends a list of messages.
- (void)sendMIDIEventList:(nonnull const struct MIDIEventList *)eventList API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
