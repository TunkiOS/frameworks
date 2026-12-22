#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVFAudio/AVAudioTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMusicEvent : NSObject
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDINoteEvent : AVMusicEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel key:(UInt32)keyNum velocity:(UInt32)velocity duration:(AVMusicTimeStamp)duration;
@property (readwrite) UInt32 channel;
@property (readwrite) UInt32 key;
@property (readwrite) UInt32 velocity;
@property (readwrite) AVMusicTimeStamp duration;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIChannelEvent : AVMusicEvent
@property (readwrite) UInt32 channel;
@end

enum __attribute__((enum_extensibility(open))) AVMIDIControlChangeMessageType : NSInteger;
typedef enum AVMIDIControlChangeMessageType AVMIDIControlChangeMessageType;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) AVMIDIControlChangeMessageType : NSInteger {
    AVMIDIControlChangeMessageTypeBankSelect = 0,
    AVMIDIControlChangeMessageTypeModWheel = 1,
    AVMIDIControlChangeMessageTypeBreath = 2,
    AVMIDIControlChangeMessageTypeFoot = 4,
    AVMIDIControlChangeMessageTypePortamentoTime = 5,
    AVMIDIControlChangeMessageTypeDataEntry = 6,
    AVMIDIControlChangeMessageTypeVolume = 7,
    AVMIDIControlChangeMessageTypeBalance = 8,
    AVMIDIControlChangeMessageTypePan = 10,
    AVMIDIControlChangeMessageTypeExpression = 11,
    AVMIDIControlChangeMessageTypeSustain = 64,
    AVMIDIControlChangeMessageTypePortamento = 65,
    AVMIDIControlChangeMessageTypeSostenuto = 66,
    AVMIDIControlChangeMessageTypeSoft = 67,
    AVMIDIControlChangeMessageTypeLegatoPedal = 68,
    AVMIDIControlChangeMessageTypeHold2Pedal = 69,
    AVMIDIControlChangeMessageTypeFilterResonance = 71,
    AVMIDIControlChangeMessageTypeReleaseTime = 72,
    AVMIDIControlChangeMessageTypeAttackTime = 73,
    AVMIDIControlChangeMessageTypeBrightness = 74,
    AVMIDIControlChangeMessageTypeDecayTime = 75,
    AVMIDIControlChangeMessageTypeVibratoRate = 76,
    AVMIDIControlChangeMessageTypeVibratoDepth = 77,
    AVMIDIControlChangeMessageTypeVibratoDelay = 78,
    AVMIDIControlChangeMessageTypeReverbLevel = 91,
    AVMIDIControlChangeMessageTypeChorusLevel = 93,
    AVMIDIControlChangeMessageTypeRPN_LSB = 100,
    AVMIDIControlChangeMessageTypeRPN_MSB = 101,
    AVMIDIControlChangeMessageTypeAllSoundOff = 120,
    AVMIDIControlChangeMessageTypeResetAllControllers = 121,
    AVMIDIControlChangeMessageTypeAllNotesOff = 123,
    AVMIDIControlChangeMessageTypeOmniModeOff = 124,
    AVMIDIControlChangeMessageTypeOmniModeOn = 125,
    AVMIDIControlChangeMessageTypeMonoModeOn = 126,
    AVMIDIControlChangeMessageTypeMonoModeOff = 127
};

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIControlChangeEvent : AVMIDIChannelEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel messageType:(AVMIDIControlChangeMessageType)messageType value:(UInt32)value;
@property (readonly) AVMIDIControlChangeMessageType messageType;
@property (readonly) UInt32 value;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIPolyPressureEvent : AVMIDIChannelEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel key:(UInt32)key pressure:(UInt32)pressure;
@property (readwrite) UInt32 key;
@property (readwrite) UInt32 pressure;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIProgramChangeEvent : AVMIDIChannelEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel programNumber:(UInt32)programNumber;
@property (readwrite) UInt32 programNumber;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIChannelPressureEvent : AVMIDIChannelEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel pressure:(UInt32)pressure;
@property (readwrite) UInt32 pressure;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIPitchBendEvent : AVMIDIChannelEvent
- (nonnull instancetype)initWithChannel:(UInt32)channel value:(UInt32)value;
@property (readwrite) UInt32 value;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDISysexEvent : AVMusicEvent
- (nonnull instancetype)initWithData:(nonnull NSData *)data;
@property (readonly) UInt32 sizeInBytes;
@end

enum __attribute__((enum_extensibility(open))) AVMIDIMetaEventType : NSInteger;
typedef enum AVMIDIMetaEventType AVMIDIMetaEventType;

enum API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos) AVMIDIMetaEventType : NSInteger {
    AVMIDIMetaEventTypeSequenceNumber = 0,
    AVMIDIMetaEventTypeText = 1,
    AVMIDIMetaEventTypeCopyright = 2,
    AVMIDIMetaEventTypeTrackName = 3,
    AVMIDIMetaEventTypeInstrument = 4,
    AVMIDIMetaEventTypeLyric = 5,
    AVMIDIMetaEventTypeMarker = 6,
    AVMIDIMetaEventTypeCuePoint = 7,
    AVMIDIMetaEventTypeMidiChannel = 32,
    AVMIDIMetaEventTypeMidiPort = 33,
    AVMIDIMetaEventTypeEndOfTrack = 47,
    AVMIDIMetaEventTypeTempo = 81,
    AVMIDIMetaEventTypeSmpteOffset = 84,
    AVMIDIMetaEventTypeTimeSignature = 88,
    AVMIDIMetaEventTypeKeySignature = 89,
    AVMIDIMetaEventTypeProprietaryEvent = 127
};

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMIDIMetaEvent : AVMusicEvent
- (nonnull instancetype)initWithType:(AVMIDIMetaEventType)type data:(nonnull NSData *)data;
@property (readonly) AVMIDIMetaEventType type;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVMusicUserEvent : AVMusicEvent
- (nonnull instancetype)initWithData:(nonnull NSData *)data;
@property (readonly) UInt32 sizeInBytes;
@end

extern const UInt32 AVExtendedNoteOnEventDefaultInstrument API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVExtendedNoteOnEvent : AVMusicEvent
- (nonnull instancetype)initWithMIDINote:(float)midiNote velocity:(float)velocity groupID:(UInt32)groupID duration:(AVMusicTimeStamp)duration;
- (nonnull instancetype)initWithMIDINote:(float)midiNote velocity:(float)velocity instrumentID:(UInt32)instrumentID groupID:(UInt32)groupID duration:(AVMusicTimeStamp)duration;
@property (readwrite) float midiNote;
@property (readwrite) float velocity;
@property (readwrite) UInt32 instrumentID;
@property (readwrite) UInt32 groupID;
@property (readwrite) AVMusicTimeStamp duration;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVParameterEvent : AVMusicEvent
- (nonnull instancetype)initWithParameterID:(UInt32)parameterID scope:(UInt32)scope element:(UInt32)element value:(float)value;
@property (readwrite) UInt32 parameterID;
@property (readwrite) UInt32 scope;
@property (readwrite) UInt32 element;
@property (readwrite) float value;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVAUPresetEvent : AVMusicEvent
- (nonnull instancetype)initWithScope:(UInt32)scope element:(UInt32)element dictionary:(nonnull NSDictionary *)presetDictionary;
@property (readwrite) UInt32 scope;
@property (readwrite) UInt32 element;
@property (readonly, copy) NSDictionary * _Nonnull presetDictionary;
@end

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface AVExtendedTempoEvent : AVMusicEvent
- (nonnull instancetype)initWithTempo:(double)tempo;
@property (readwrite) double tempo;
@end

#ifdef __cplusplus
}
#endif
