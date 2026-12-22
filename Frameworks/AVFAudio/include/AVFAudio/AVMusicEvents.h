#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFAudio/AVAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that happens at a beat of a track.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMusicEvent : NSObject
@end

/// A note.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDINoteEvent : AVMusicEvent
/// Makes a note.
- (nonnull instancetype)initWithChannel:(UInt32)channel key:(UInt32)keyNum velocity:(UInt32)velocity duration:(AVMusicTimeStamp)duration;
/// The MIDI channel, from 0.
@property (readwrite) UInt32 channel;
/// The number of the key, where 60 is the middle C.
@property (readwrite) UInt32 key;
/// How hard the key is struck, from 0 to 127.
@property (readwrite) UInt32 velocity;
/// How long it lasts, in beats.
@property (readwrite) AVMusicTimeStamp duration;
@end

/// A message for a channel.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIChannelEvent : AVMusicEvent
/// The MIDI channel, from 0.
@property (readwrite) UInt32 channel;
@end

enum __attribute__((enum_extensibility(open))) AVMIDIControlChangeMessageType : NSInteger;
typedef enum AVMIDIControlChangeMessageType AVMIDIControlChangeMessageType;

/// The controllers.
enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) AVMIDIControlChangeMessageType : NSInteger {
    /// The bank that sounds are chosen from.
    AVMIDIControlChangeMessageTypeBankSelect = 0,
    /// The wheel for vibrato.
    AVMIDIControlChangeMessageTypeModWheel = 1,
    /// What is blown into.
    AVMIDIControlChangeMessageTypeBreath = 2,
    /// A pedal.
    AVMIDIControlChangeMessageTypeFoot = 4,
    /// How long gliding from note to note takes.
    AVMIDIControlChangeMessageTypePortamentoTime = 5,
    /// A value for the chosen parameter.
    AVMIDIControlChangeMessageTypeDataEntry = 6,
    /// How loud the channel is.
    AVMIDIControlChangeMessageTypeVolume = 7,
    /// How loud the left side is against the right.
    AVMIDIControlChangeMessageTypeBalance = 8,
    /// Where the channel is between left and right.
    AVMIDIControlChangeMessageTypePan = 10,
    /// How loud it is within its volume.
    AVMIDIControlChangeMessageTypeExpression = 11,
    /// The pedal that holds notes.
    AVMIDIControlChangeMessageTypeSustain = 64,
    /// Whether notes glide.
    AVMIDIControlChangeMessageTypePortamento = 65,
    /// The pedal that holds the notes that are down.
    AVMIDIControlChangeMessageTypeSostenuto = 66,
    /// The pedal that makes notes softer.
    AVMIDIControlChangeMessageTypeSoft = 67,
    /// The pedal that binds notes.
    AVMIDIControlChangeMessageTypeLegatoPedal = 68,
    /// Another pedal that holds notes.
    AVMIDIControlChangeMessageTypeHold2Pedal = 69,
    /// How sharp the filter is.
    AVMIDIControlChangeMessageTypeFilterResonance = 71,
    /// How long a note takes to end.
    AVMIDIControlChangeMessageTypeReleaseTime = 72,
    /// How long a note takes to begin.
    AVMIDIControlChangeMessageTypeAttackTime = 73,
    /// How bright the sound is.
    AVMIDIControlChangeMessageTypeBrightness = 74,
    /// How long a note takes to calm down.
    AVMIDIControlChangeMessageTypeDecayTime = 75,
    /// How fast the vibrato is.
    AVMIDIControlChangeMessageTypeVibratoRate = 76,
    /// How strong the vibrato is.
    AVMIDIControlChangeMessageTypeVibratoDepth = 77,
    /// How late the vibrato begins.
    AVMIDIControlChangeMessageTypeVibratoDelay = 78,
    /// How much echo there is.
    AVMIDIControlChangeMessageTypeReverbLevel = 91,
    /// How much chorus there is.
    AVMIDIControlChangeMessageTypeChorusLevel = 93,
    /// The parameter to be set, its low part.
    AVMIDIControlChangeMessageTypeRPN_LSB = 100,
    /// The parameter to be set, its high part.
    AVMIDIControlChangeMessageTypeRPN_MSB = 101,
    /// Silences everything at once.
    AVMIDIControlChangeMessageTypeAllSoundOff = 120,
    /// Puts all controllers back.
    AVMIDIControlChangeMessageTypeResetAllControllers = 121,
    /// Lets go of all keys.
    AVMIDIControlChangeMessageTypeAllNotesOff = 123,
    /// Listens to its own channel.
    AVMIDIControlChangeMessageTypeOmniModeOff = 124,
    /// Listens to all channels.
    AVMIDIControlChangeMessageTypeOmniModeOn = 125,
    /// Plays one note at a time.
    AVMIDIControlChangeMessageTypeMonoModeOn = 126,
    /// Plays several notes at a time.
    AVMIDIControlChangeMessageTypeMonoModeOff = 127
};

/// A controller that is moved.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIControlChangeEvent : AVMIDIChannelEvent
/// Makes one for a controller and its value.
- (nonnull instancetype)initWithChannel:(UInt32)channel messageType:(AVMIDIControlChangeMessageType)messageType value:(UInt32)value;
/// Which controller.
@property (readonly) AVMIDIControlChangeMessageType messageType;
/// Where it is moved to, from 0 to 127.
@property (readonly) UInt32 value;
@end

/// How hard one key is pressed.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIPolyPressureEvent : AVMIDIChannelEvent
/// Makes one for a key.
- (nonnull instancetype)initWithChannel:(UInt32)channel key:(UInt32)key pressure:(UInt32)pressure;
/// The number of the key, where 60 is the middle C.
@property (readwrite) UInt32 key;
/// How hard it is pressed, from 0 to 127.
@property (readwrite) UInt32 pressure;
@end

/// Another sound.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIProgramChangeEvent : AVMIDIChannelEvent
/// Makes one for a sound.
- (nonnull instancetype)initWithChannel:(UInt32)channel programNumber:(UInt32)programNumber;
/// The number of the sound, from 0.
@property (readwrite) UInt32 programNumber;
@end

/// How hard the keys of a channel are pressed.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIChannelPressureEvent : AVMIDIChannelEvent
/// Makes one for a channel.
- (nonnull instancetype)initWithChannel:(UInt32)channel pressure:(UInt32)pressure;
/// How hard it is pressed, from 0 to 127.
@property (readwrite) UInt32 pressure;
@end

/// A bend of the pitch.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIPitchBendEvent : AVMIDIChannelEvent
/// Makes one for a channel.
- (nonnull instancetype)initWithChannel:(UInt32)channel value:(UInt32)value;
/// How far, from 0 to 16383; 8192 is not at all.
@property (readwrite) UInt32 value;
@end

/// A message for a certain device.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDISysexEvent : AVMusicEvent
/// Makes one that holds some bytes.
- (nonnull instancetype)initWithData:(nonnull NSData *)data;
/// How many bytes it holds.
@property (readonly) UInt32 sizeInBytes;
@end

enum __attribute__((enum_extensibility(open))) AVMIDIMetaEventType : NSInteger;
typedef enum AVMIDIMetaEventType AVMIDIMetaEventType;

/// What else a MIDI file says.
enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) AVMIDIMetaEventType : NSInteger {
    /// The number of the piece.
    AVMIDIMetaEventTypeSequenceNumber = 0,
    /// Any text.
    AVMIDIMetaEventTypeText = 1,
    /// Whose it is.
    AVMIDIMetaEventTypeCopyright = 2,
    /// The name of the track.
    AVMIDIMetaEventTypeTrackName = 3,
    /// The name of the instrument.
    AVMIDIMetaEventTypeInstrument = 4,
    /// What is sung.
    AVMIDIMetaEventTypeLyric = 5,
    /// The name of a place in the music.
    AVMIDIMetaEventTypeMarker = 6,
    /// What happens on the stage.
    AVMIDIMetaEventTypeCuePoint = 7,
    /// The channel for what follows.
    AVMIDIMetaEventTypeMidiChannel = 32,
    /// The port for the track.
    AVMIDIMetaEventTypeMidiPort = 33,
    /// The end.
    AVMIDIMetaEventTypeEndOfTrack = 47,
    /// How fast it is.
    AVMIDIMetaEventTypeTempo = 81,
    /// When the track starts.
    AVMIDIMetaEventTypeSmpteOffset = 84,
    /// The beats in a bar.
    AVMIDIMetaEventTypeTimeSignature = 88,
    /// The key of the music.
    AVMIDIMetaEventTypeKeySignature = 89,
    /// Something a maker defined.
    AVMIDIMetaEventTypeProprietaryEvent = 127
};

/// Something a MIDI file says besides notes.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIMetaEvent : AVMusicEvent
/// Makes one that holds some bytes.
- (nonnull instancetype)initWithType:(AVMIDIMetaEventType)type data:(nonnull NSData *)data;
/// What it says.
@property (readonly) AVMIDIMetaEventType type;
@end

/// Something of the program's own, handed to the sequencer's callback.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMusicUserEvent : AVMusicEvent
/// Makes one that holds some bytes.
- (nonnull instancetype)initWithData:(nonnull NSData *)data;
/// How many bytes it holds.
@property (readonly) UInt32 sizeInBytes;
@end

/// Stands for the instrument that is chosen.
extern const UInt32 AVExtendedNoteOnEventDefaultInstrument API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

/// A note with a pitch between the keys.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVExtendedNoteOnEvent : AVMusicEvent
/// Makes a note for the instrument that is chosen.
- (nonnull instancetype)initWithMIDINote:(float)midiNote velocity:(float)velocity groupID:(UInt32)groupID duration:(AVMusicTimeStamp)duration;
/// Makes a note for an instrument.
- (nonnull instancetype)initWithMIDINote:(float)midiNote velocity:(float)velocity instrumentID:(UInt32)instrumentID groupID:(UInt32)groupID duration:(AVMusicTimeStamp)duration;
/// The key, with parts of it.
@property (readwrite) float midiNote;
/// How hard it is struck, from 0 to 127, with parts.
@property (readwrite) float velocity;
/// The instrument.
@property (readwrite) UInt32 instrumentID;
/// The group, which stands for the channel.
@property (readwrite) UInt32 groupID;
/// How long it lasts, in beats.
@property (readwrite) AVMusicTimeStamp duration;
@end

/// A parameter of an audio unit that is set.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVParameterEvent : AVMusicEvent
/// Makes one for a parameter.
- (nonnull instancetype)initWithParameterID:(UInt32)parameterID scope:(UInt32)scope element:(UInt32)element value:(float)value;
/// Which parameter.
@property (readwrite) UInt32 parameterID;
/// The scope of the audio unit it is for.
@property (readwrite) UInt32 scope;
/// The element of the scope.
@property (readwrite) UInt32 element;
/// What it is set to.
@property (readwrite) float value;
@end

/// Settings of an audio unit that are loaded.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVAUPresetEvent : AVMusicEvent
/// Makes one for some settings.
- (nonnull instancetype)initWithScope:(UInt32)scope element:(UInt32)element dictionary:(nonnull NSDictionary *)presetDictionary;
/// The scope of the audio unit it is for.
@property (readwrite) UInt32 scope;
/// The element of the scope.
@property (readwrite) UInt32 element;
/// The settings.
@property (readonly, copy) NSDictionary * _Nonnull presetDictionary;
@end

/// Another tempo.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVExtendedTempoEvent : AVMusicEvent
/// Makes one for some beats in a minute.
- (nonnull instancetype)initWithTempo:(double)tempo;
/// The beats in a minute.
@property (readwrite) double tempo;
@end

#ifdef __cplusplus
}
#endif
