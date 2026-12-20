/*
 * Constants for MIDI messages and functions that build the 32- and 64-bit
 * Universal MIDI Packet words the other headers' event lists carry.
 */
#ifndef CoreMIDI_MIDIMessage_h
#define CoreMIDI_MIDIMessage_h

#include <CoreFoundation/CFBase.h>
#include <CoreMIDI/MIDIServices.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma mark -
#pragma mark MIDI message constants

/** The message type, held in the top four bits of a packet's first word. */
typedef CF_ENUM(unsigned int, MIDIMessageType) {
	/** Utility messages, such as no-operation and jitter-reduction timing. */
	kMIDIMessageTypeUtility = 0x0,
	/** System real-time and system common messages. */
	kMIDIMessageTypeSystem = 0x1,
	/** MIDI 1.0 channel voice messages in one word. */
	kMIDIMessageTypeChannelVoice1 = 0x2,
	/** Seven-bit system exclusive data in two words. */
	kMIDIMessageTypeSysEx = 0x3,
	/** MIDI 2.0 channel voice messages in two words. */
	kMIDIMessageTypeChannelVoice2 = 0x4,
	/** Eight-bit system exclusive and mixed data sets in four words. */
	kMIDIMessageTypeData128 = 0x5,
	/** Flexible data messages in four words. */
	kMIDIMessageTypeFlexData = 0xD,
	/** A type this header does not name. */
	kMIDIMessageTypeUnknownF = 0xF,
	/** Stream messages about endpoints and function blocks. */
	kMIDIMessageTypeStream = 0xF,
	/** Not a valid type. */
	kMIDIMessageTypeInvalid = 0xFF,
};

/** Channel voice statuses, held in the status nibble of a message. */
typedef CF_ENUM(unsigned int, MIDICVStatus) {
	/** A note stops. */
	kMIDICVStatusNoteOff			=	0x8,
	/** A note starts. */
	kMIDICVStatusNoteOn				=	0x9,
	/** Pressure on one held note. */
	kMIDICVStatusPolyPressure		=	0xA,
	/** A controller changes. */
	kMIDICVStatusControlChange		=	0xB,
	/** A program is selected. */
	kMIDICVStatusProgramChange		=	0xC,
	/** Pressure on the channel as a whole. */
	kMIDICVStatusChannelPressure	=	0xD,
	/** The pitch wheel moves. */
	kMIDICVStatusPitchBend			=	0xE,
	/** MIDI 2.0: a registered per-note controller. */
	kMIDICVStatusRegisteredPNC			= 	0x0,
	/** MIDI 2.0: an assignable per-note controller. */
	kMIDICVStatusAssignablePNC			=	0x1,
	/** MIDI 2.0: a registered controller. */
	kMIDICVStatusRegisteredControl		=	0x2,
	/** MIDI 2.0: an assignable controller. */
	kMIDICVStatusAssignableControl		=	0x3,
	/** MIDI 2.0: a relative registered controller. */
	kMIDICVStatusRelRegisteredControl	= 	0x4,
	/** MIDI 2.0: a relative assignable controller. */
	kMIDICVStatusRelAssignableControl	=	0x5,
	/** MIDI 2.0: pitch bend of one note. */
	kMIDICVStatusPerNotePitchBend		=	0x6,
	/** MIDI 2.0: per-note management. */
	kMIDICVStatusPerNoteMgmt			=	0xF
};

/** System message status bytes. */
typedef CF_ENUM(unsigned int, MIDISystemStatus) {
	/** Begins a system exclusive message. */
	kMIDIStatusStartOfExclusive		= 0xF0,
	/** Ends a system exclusive message. */
	kMIDIStatusEndOfExclusive		= 0xF7,
	/** A quarter frame of MIDI time code. */
	kMIDIStatusMTC					= 0xF1,
	/** A position in a song. */
	kMIDIStatusSongPosPointer		= 0xF2,
	/** A song is selected. */
	kMIDIStatusSongSelect			= 0xF3,
	/** A request to tune. */
	kMIDIStatusTuneRequest			= 0xF6,
	/** A tick of the timing clock. */
	kMIDIStatusTimingClock			= 0xF8,
	/** Playback starts. */
	kMIDIStatusStart				= 0xFA,
	/** Playback resumes. */
	kMIDIStatusContinue				= 0xFB,
	/** Playback stops. */
	kMIDIStatusStop					= 0xFC,
	/** A sign that the sender is still there. */
	kMIDIStatusActiveSending		= 0xFE,
	/** The same sign, under its older name. */
	kMIDIStatusActiveSensing		= kMIDIStatusActiveSending,
	/** Every device returns to its starting state. */
	kMIDIStatusSystemReset			= 0xFF
};

/** Which part of a system exclusive message a packet carries. */
typedef CF_ENUM(unsigned int, MIDISysExStatus) {
	/** The whole message. */
	kMIDISysExStatusComplete        = 0x0,
	/** The first part. */
	kMIDISysExStatusStart           = 0x1,
	/** A middle part. */
	kMIDISysExStatusContinue        = 0x2,
	/** The last part. */
	kMIDISysExStatusEnd             = 0x3,
	/** The header of a mixed data set. */
	kMIDISysExStatusMixedDataSetHeader	= 0x8,
	/** A payload part of a mixed data set. */
	kMIDISysExStatusMixedDataSetPayload	= 0x9
};

/** Utility message statuses. */
typedef CF_ENUM(unsigned int, MIDIUtilityStatus) {
	/** Nothing. */
	kMIDIUtilityStatusNOOP = 0x0,
	/** The sender's clock, for jitter reduction. */
	kMIDIUtilityStatusJitterReductionClock = 0x1,
	/** The time a message was sent, for jitter reduction. */
	kMIDIUtilityStatusJitterReductionTimestamp = 0x2,
	/** The number of delta clockstamp ticks in a quarter note. */
	kMIDIUtilityStatusDeltaClockstampTicksPerQuarterNote = 0x3,
	/** Ticks since the last event. */
	kMIDIUtilityStatusTicksSinceLastEvent = 0x4
};

/** What the attribute of a MIDI 2.0 note message means. */
typedef CF_ENUM(UInt8, MIDINoteAttribute) {
	/** No attribute. */
	kMIDINoteAttributeNone					= 0x0,
	/** Defined by the maker of the device. */
	kMIDINoteAttributeManufacturerSpecific	= 0x1,
	/** Defined by a profile. */
	kMIDINoteAttributeProfileSpecific		= 0x2,
	/** A pitch, in the format the MIDI 2.0 specification gives. */
	kMIDINoteAttributePitch					= 0x3
};

#pragma mark -
#pragma mark Integer types

/** A two-bit value. */
typedef UInt8 MIDIUInteger2;
/** A four-bit value. */
typedef UInt8 MIDIUInteger4;
/** A seven-bit value. */
typedef UInt8 MIDIUInteger7;
/** A fourteen-bit value. */
typedef UInt16 MIDIUInteger14;
/** A twenty-eight-bit value. */
typedef UInt32 MIDIUInteger28;

/** The largest two-bit value. */
static const MIDIUInteger2 kMIDIUInteger2Max = 0x3;
/** The largest four-bit value. */
static const MIDIUInteger4 kMIDIUInteger4Max = 0xF;
/** The largest seven-bit value. */
static const MIDIUInteger7 kMIDIUInteger7Max = 0x7F;
/** The largest fourteen-bit value. */
static const MIDIUInteger14 kMIDIUInteger14Max = 0x3FFF;
/** The largest twenty-eight-bit value. */
static const MIDIUInteger28 kMIDIUInteger28Max = 0xFFFFFFF;

/** A group of a Universal MIDI Packet stream, zero to fifteen. */
typedef MIDIUInteger4 MIDIUMPGroupNumber;
/** A channel, zero to fifteen. */
typedef MIDIUInteger4 MIDIChannelNumber;

#pragma mark -
#pragma mark Universal MIDI Packet structures

#pragma pack(push, 4)

/** A message that takes one word. */
typedef UInt32 MIDIMessage_32;

/** A message that takes two words. */
typedef struct MIDIMessage_64 {
	/** The first word. */
	UInt32 word0;
	/** The second word. */
	UInt32 word1;
} MIDIMessage_64;

/** A message that takes three words. */
typedef struct MIDIMessage_96 {
	/** The first word. */
	UInt32 word0;
	/** The second word. */
	UInt32 word1;
	/** The third word. */
	UInt32 word2;
} MIDIMessage_96;

/** A message that takes four words. */
typedef struct MIDIMessage_128 {
	/** The first word. */
	UInt32 word0;
	/** The second word. */
	UInt32 word1;
	/** The third word. */
	UInt32 word2;
	/** The fourth word. */
	UInt32 word3;
} MIDIMessage_128;

#pragma pack(pop)

#pragma mark -
#pragma mark Building messages

/** The message type of a packet, read from its first word. */
CF_INLINE MIDIMessageType MIDIMessageTypeForUPWord(const UInt32 word)
{
	return (MIDIMessageType)((word >> 28) & 0xF);
}

/** A MIDI 1.0 channel voice message in a single word. */
CF_INLINE MIDIMessage_32 MIDI1UPChannelVoiceMessage(UInt8 group, UInt8 status, UInt8 channel, UInt8 data1, UInt8 data2)
{
	UInt32 word = (UInt32)kMIDIMessageTypeChannelVoice1 << 28;
	word |= (UInt32)(group & 0xF) << 24;
	word |= (UInt32)(status & 0xF) << 20;
	word |= (UInt32)(channel & 0xF) << 16;
	word |= (UInt32)(data1 & 0x7F) << 8;
	word |= (UInt32)(data2 & 0x7F);
	return word;
}

/** A MIDI 1.0 note-off message. */
CF_INLINE MIDIMessage_32 MIDI1UPNoteOff(UInt8 group, UInt8 channel, UInt8 noteNumber, UInt8 velocity)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusNoteOff, channel, noteNumber, velocity);
}

/** A MIDI 1.0 note-on message. */
CF_INLINE MIDIMessage_32 MIDI1UPNoteOn(UInt8 group, UInt8 channel, UInt8 noteNumber, UInt8 velocity)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusNoteOn, channel, noteNumber, velocity);
}

/** A MIDI 1.0 polyphonic pressure message. */
CF_INLINE MIDIMessage_32 MIDI1UPPolyPressure(UInt8 group, UInt8 channel, UInt8 noteNumber, UInt8 pressure)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusPolyPressure, channel, noteNumber, pressure);
}

/** A MIDI 1.0 control change message. */
CF_INLINE MIDIMessage_32 MIDI1UPControlChange(UInt8 group, UInt8 channel, UInt8 index, UInt8 data)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusControlChange, channel, index, data);
}

/** A MIDI 1.0 program change message. */
CF_INLINE MIDIMessage_32 MIDI1UPProgramChange(UInt8 group, UInt8 channel, UInt8 program)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusProgramChange, channel, program, 0);
}

/** A MIDI 1.0 channel pressure message. */
CF_INLINE MIDIMessage_32 MIDI1UPChannelPressure(UInt8 group, UInt8 channel, UInt8 value)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusChannelPressure, channel, value, 0);
}

/** A MIDI 1.0 pitch bend message, given as its low and high seven bits. */
CF_INLINE MIDIMessage_32 MIDI1UPPitchBend(UInt8 group, UInt8 channel, UInt8 lsb, UInt8 msb)
{
	return MIDI1UPChannelVoiceMessage(group, kMIDICVStatusPitchBend, channel, lsb, msb);
}

/** A system common or real-time message in a single word; `status` is the whole status byte. */
CF_INLINE MIDIMessage_32 MIDI1UPSystemCommon(UInt8 group, UInt8 status, UInt8 byte1, UInt8 byte2)
{
	UInt32 word = (UInt32)kMIDIMessageTypeSystem << 28;
	word |= (UInt32)(group & 0xF) << 24;
	word |= (UInt32)status << 16;
	word |= (UInt32)(byte1 & 0x7F) << 8;
	word |= (UInt32)(byte2 & 0x7F);
	return word;
}

/** One packet of seven-bit system exclusive data: up to six bytes, of which `bytesUsed` count. */
CF_INLINE MIDIMessage_64 MIDI1UPSysEx(UInt8 group, UInt8 status, UInt8 bytesUsed, UInt8 byte1, UInt8 byte2, UInt8 byte3, UInt8 byte4, UInt8 byte5, UInt8 byte6)
{
	MIDIMessage_64 message;
	message.word0 = (UInt32)kMIDIMessageTypeSysEx << 28;
	message.word0 |= (UInt32)(group & 0xF) << 24;
	message.word0 |= (UInt32)(status & 0xF) << 20;
	message.word0 |= (UInt32)(bytesUsed & 0xF) << 16;
	message.word0 |= (UInt32)(byte1 & 0x7F) << 8;
	message.word0 |= (UInt32)(byte2 & 0x7F);
	message.word1 = (UInt32)(byte3 & 0x7F) << 24;
	message.word1 |= (UInt32)(byte4 & 0x7F) << 16;
	message.word1 |= (UInt32)(byte5 & 0x7F) << 8;
	message.word1 |= (UInt32)(byte6 & 0x7F);
	return message;
}

/** One packet of seven-bit system exclusive data taken from the bytes in [begin, end); at most six are used. */
CF_INLINE MIDIMessage_64 MIDI1UPSysExArray(UInt8 group, UInt8 status, const Byte *begin, const Byte *end)
{
	UInt8 bytes[6] = {0, 0, 0, 0, 0, 0};
	UInt8 count = 0;
	while (begin + count < end && count < 6) {
		bytes[count] = begin[count];
		count++;
	}
	return MIDI1UPSysEx(group, status, count, bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5]);
}

/** A MIDI 2.0 channel voice message built from a status, a channel, a sixteen-bit index and a 32-bit value. */
CF_INLINE MIDIMessage_64 MIDI2ChannelVoiceMessage(UInt8 group, UInt8 status, UInt8 channel, UInt16 index, UInt32 value)
{
	MIDIMessage_64 message;
	message.word0 = (UInt32)kMIDIMessageTypeChannelVoice2 << 28;
	message.word0 |= (UInt32)(group & 0xF) << 24;
	message.word0 |= (UInt32)(status & 0xF) << 20;
	message.word0 |= (UInt32)(channel & 0xF) << 16;
	message.word0 |= (UInt32)index;
	message.word1 = value;
	return message;
}

/** A MIDI 2.0 note-on message with a sixteen-bit velocity and an attribute. */
CF_INLINE MIDIMessage_64 MIDI2NoteOn(UInt8 group, UInt8 channel, UInt8 noteNumber, UInt8 attributeType, UInt16 attributeData, UInt16 velocity)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusNoteOn, channel,
		(UInt16)(((UInt16)(noteNumber & 0x7F) << 8) | attributeType),
		((UInt32)velocity << 16) | attributeData);
}

/** A MIDI 2.0 note-off message with a sixteen-bit velocity and an attribute. */
CF_INLINE MIDIMessage_64 MIDI2NoteOff(UInt8 group, UInt8 channel, UInt8 noteNumber, UInt8 attributeType, UInt16 attributeData, UInt16 velocity)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusNoteOff, channel,
		(UInt16)(((UInt16)(noteNumber & 0x7F) << 8) | attributeType),
		((UInt32)velocity << 16) | attributeData);
}

/** A MIDI 2.0 polyphonic pressure message with a 32-bit value. */
CF_INLINE MIDIMessage_64 MIDI2PolyPressure(UInt8 group, UInt8 channel, UInt8 noteNumber, UInt32 value)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusPolyPressure, channel, (UInt16)((UInt16)(noteNumber & 0x7F) << 8), value);
}

/** A MIDI 2.0 control change message with a 32-bit value. */
CF_INLINE MIDIMessage_64 MIDI2ControlChange(UInt8 group, UInt8 channel, UInt8 index, UInt32 value)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusControlChange, channel, (UInt16)((UInt16)(index & 0x7F) << 8), value);
}

/** A MIDI 2.0 program change message, with an optional bank. */
CF_INLINE MIDIMessage_64 MIDI2ProgramChange(UInt8 group, UInt8 channel, bool bankIsValid, UInt8 program, UInt8 bank_msb, UInt8 bank_lsb)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusProgramChange, channel, bankIsValid ? 1 : 0,
		((UInt32)(program & 0x7F) << 24) | ((UInt32)(bank_msb & 0x7F) << 8) | (UInt32)(bank_lsb & 0x7F));
}

/** A MIDI 2.0 channel pressure message with a 32-bit value. */
CF_INLINE MIDIMessage_64 MIDI2ChannelPressure(UInt8 group, UInt8 channel, UInt32 value)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusChannelPressure, channel, 0, value);
}

/** A MIDI 2.0 pitch bend message with a 32-bit value. */
CF_INLINE MIDIMessage_64 MIDI2PitchBend(UInt8 group, UInt8 channel, UInt32 value)
{
	return MIDI2ChannelVoiceMessage(group, kMIDICVStatusPitchBend, channel, 0, value);
}

/** A utility message that does nothing. */
CF_INLINE MIDIMessage_32 MIDINoOpMessage(void)
{
	return 0;
}

/** A jitter-reduction clock message carrying the sender's clock time. */
CF_INLINE MIDIMessage_32 MIDIJitterReductionClockMessage(UInt16 senderClockTime)
{
	return ((UInt32)kMIDIUtilityStatusJitterReductionClock << 20) | senderClockTime;
}

/** A jitter-reduction timestamp message. */
CF_INLINE MIDIMessage_32 MIDIJitterReductionTimestampMessage(UInt16 senderClockTimestamp)
{
	return ((UInt32)kMIDIUtilityStatusJitterReductionTimestamp << 20) | senderClockTimestamp;
}

/** A message stating how many delta clockstamp ticks make a quarter note. */
CF_INLINE MIDIMessage_32 MIDIDeltaClockstampTicksPerQuarterNoteMessage(UInt16 ticksPerQuarterNote)
{
	return ((UInt32)kMIDIUtilityStatusDeltaClockstampTicksPerQuarterNote << 20) | ticksPerQuarterNote;
}

/** A message stating how many ticks have passed since the last event. */
CF_INLINE MIDIMessage_32 MIDITicksSinceLastEventMessage(UInt32 ticksSinceLastEvent)
{
	return ((UInt32)kMIDIUtilityStatusTicksSinceLastEvent << 20) | (ticksSinceLastEvent & 0xFFFFF);
}

#ifdef __cplusplus
}
#endif

#endif
