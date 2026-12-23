#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <AudioToolbox/MusicDevice.h>
#include <AudioToolbox/AUGraph.h>
#include <CoreMIDI/MIDIServices.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// Nothing.
    kMusicEventType_NULL = 0,
    /// An ExtendedNoteOnEvent.
    kMusicEventType_ExtendedNote = 1,
    /// An ExtendedTempoEvent.
    kMusicEventType_ExtendedTempo = 3,
    /// A MusicEventUserData.
    kMusicEventType_User = 4,
    /// A MIDIMetaEvent.
    kMusicEventType_Meta = 5,
    /// A MIDINoteMessage.
    kMusicEventType_MIDINoteMessage = 6,
    /// A MIDIChannelMessage.
    kMusicEventType_MIDIChannelMessage = 7,
    /// A MIDIRawData.
    kMusicEventType_MIDIRawData = 8,
    /// A ParameterEvent.
    kMusicEventType_Parameter = 9,
    /// An AUPresetEvent.
    kMusicEventType_AUPreset = 10
};
#else

enum {
    /// Nothing.
    kMusicEventType_NULL = 0,
    /// An ExtendedNoteOnEvent.
    kMusicEventType_ExtendedNote = 1,
    /// An ExtendedTempoEvent.
    kMusicEventType_ExtendedTempo = 3,
    /// A MusicEventUserData.
    kMusicEventType_User = 4,
    /// A MIDIMetaEvent.
    kMusicEventType_Meta = 5,
    /// A MIDINoteMessage.
    kMusicEventType_MIDINoteMessage = 6,
    /// A MIDIChannelMessage.
    kMusicEventType_MIDIChannelMessage = 7,
    /// A MIDIRawData.
    kMusicEventType_MIDIRawData = 8,
    /// A ParameterEvent.
    kMusicEventType_Parameter = 9,
    /// An AUPresetEvent.
    kMusicEventType_AUPreset = 10
};
#endif
typedef UInt32 MusicEventType;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MusicSequenceLoadFlags : UInt32;
typedef enum MusicSequenceLoadFlags MusicSequenceLoadFlags;

enum MusicSequenceLoadFlags : UInt32 {
    kMusicSequenceLoadSMF_PreserveTracks = 0,
    kMusicSequenceLoadSMF_ChannelsToTracks = (1 << 0)
};
#else
typedef UInt32 MusicSequenceLoadFlags;

enum {
    kMusicSequenceLoadSMF_PreserveTracks = 0,
    kMusicSequenceLoadSMF_ChannelsToTracks = (1 << 0)
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MusicSequenceType : UInt32;
typedef enum MusicSequenceType MusicSequenceType;

enum MusicSequenceType : UInt32 {
    /// Times are beats, and tempos say how long they last.
    kMusicSequenceType_Beats = 'beat',
    /// Times are seconds.
    kMusicSequenceType_Seconds = 'secs',
    /// Times are samples.
    kMusicSequenceType_Samples = 'samp'
};
#else
typedef UInt32 MusicSequenceType;

enum {
    /// Times are beats, and tempos say how long they last.
    kMusicSequenceType_Beats = 'beat',
    /// Times are seconds.
    kMusicSequenceType_Seconds = 'secs',
    /// Times are samples.
    kMusicSequenceType_Samples = 'samp'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) MusicSequenceFileTypeID : UInt32;
typedef enum MusicSequenceFileTypeID MusicSequenceFileTypeID;

enum MusicSequenceFileTypeID : UInt32 {
    kMusicSequenceFile_AnyType = 0,
    kMusicSequenceFile_MIDIType = 'midi',
    kMusicSequenceFile_iMelodyType = 'imel'
};
#else
typedef UInt32 MusicSequenceFileTypeID;

enum {
    kMusicSequenceFile_AnyType = 0,
    kMusicSequenceFile_MIDIType = 'midi',
    kMusicSequenceFile_iMelodyType = 'imel'
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MusicSequenceFileFlags : UInt32;
typedef enum MusicSequenceFileFlags MusicSequenceFileFlags;

enum MusicSequenceFileFlags : UInt32 {
    kMusicSequenceFileFlags_Default = 0,
    kMusicSequenceFileFlags_EraseFile = 1
};
#else
typedef UInt32 MusicSequenceFileFlags;

enum {
    kMusicSequenceFileFlags_Default = 0,
    kMusicSequenceFileFlags_EraseFile = 1
};
#endif
typedef Float64 MusicTimeStamp;

/// A note, with how long it lasts.
struct MIDINoteMessage {
    UInt8 channel;
    UInt8 note;
    UInt8 velocity;
    UInt8 releaseVelocity;
    Float32 duration;
};
typedef struct MIDINoteMessage MIDINoteMessage;

/// A message to one channel.
struct MIDIChannelMessage {
    UInt8 status;
    UInt8 data1;
    UInt8 data2;
    UInt8 reserved;
};
typedef struct MIDIChannelMessage MIDIChannelMessage;

/// Bytes that are sent as they are.
struct MIDIRawData {
    UInt32 length;
    UInt8 data[1];
};
typedef struct MIDIRawData MIDIRawData;

/// Something that a MIDI file says but doesn't play, such as a name.
struct MIDIMetaEvent {
    UInt8 metaEventType;
    UInt8 unused1;
    UInt8 unused2;
    UInt8 unused3;
    UInt32 dataLength;
    UInt8 data[1];
};
typedef struct MIDIMetaEvent MIDIMetaEvent;

/// Bytes that mean something to the program only.
struct MusicEventUserData {
    UInt32 length;
    UInt8 data[1];
};
typedef struct MusicEventUserData MusicEventUserData;

/// A note for an instrument, that can be between those of MIDI.
struct ExtendedNoteOnEvent {
    MusicDeviceInstrumentID instrumentID;
    MusicDeviceGroupID groupID;
    Float32 duration;
    MusicDeviceNoteParams extendedParams;
};
typedef struct ExtendedNoteOnEvent ExtendedNoteOnEvent;

/// A new value for a parameter of a unit.
struct ParameterEvent {
    AudioUnitParameterID parameterID;
    AudioUnitScope scope;
    AudioUnitElement element;
    AudioUnitParameterValue value;
};
typedef struct ParameterEvent ParameterEvent;

/// A tempo in beats a minute.
struct ExtendedTempoEvent {
    Float64 bpm;
};
typedef struct ExtendedTempoEvent ExtendedTempoEvent;

/// A setting for a unit.
struct AUPresetEvent {
    AudioUnitScope scope;
    AudioUnitElement element;
    CFPropertyListRef _Nonnull preset;
};
typedef struct AUPresetEvent AUPresetEvent;

/// A bar, a beat in it, and a part of that beat.
struct CABarBeatTime {
    SInt32 bar;
    UInt16 beat;
    UInt16 subbeat;
    UInt16 subbeatDivisor;
    UInt16 reserved;
};
typedef struct CABarBeatTime CABarBeatTime;
struct OpaqueMusicPlayer;
typedef struct OpaqueMusicPlayer *MusicPlayer;
struct OpaqueMusicSequence;
typedef struct OpaqueMusicSequence *MusicSequence;
struct OpaqueMusicTrack;
typedef struct OpaqueMusicTrack *MusicTrack;
struct OpaqueMusicEventIterator;
typedef struct OpaqueMusicEventIterator *MusicEventIterator;
/// Is told, while the sequence plays, that one of the program's own events has come.
typedef void (*MusicSequenceUserCallback)(void * _Nullable, MusicSequence _Nonnull, MusicTrack _Nonnull, MusicTimeStamp, const MusicEventUserData * _Nonnull, MusicTimeStamp, MusicTimeStamp) __attribute__((nonblocking));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioToolboxErr_InvalidSequenceType = -10846,
    kAudioToolboxErr_TrackIndexError = -10859,
    kAudioToolboxErr_TrackNotFound = -10858,
    kAudioToolboxErr_EndOfTrack = -10857,
    kAudioToolboxErr_StartOfTrack = -10856,
    kAudioToolboxErr_IllegalTrackDestination = -10855,
    kAudioToolboxErr_NoSequence = -10854,
    kAudioToolboxErr_InvalidEventType = -10853,
    kAudioToolboxErr_InvalidPlayerState = -10852,
    kAudioToolboxErr_CannotDoInCurrentContext = -10863,
    kAudioToolboxError_NoTrackDestination = -66720
};
#else

enum {
    kAudioToolboxErr_InvalidSequenceType = -10846,
    kAudioToolboxErr_TrackIndexError = -10859,
    kAudioToolboxErr_TrackNotFound = -10858,
    kAudioToolboxErr_EndOfTrack = -10857,
    kAudioToolboxErr_StartOfTrack = -10856,
    kAudioToolboxErr_IllegalTrackDestination = -10855,
    kAudioToolboxErr_NoSequence = -10854,
    kAudioToolboxErr_InvalidEventType = -10853,
    kAudioToolboxErr_InvalidPlayerState = -10852,
    kAudioToolboxErr_CannotDoInCurrentContext = -10863,
    kAudioToolboxError_NoTrackDestination = -66720
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// How much of the end is repeated.
    kSequenceTrackProperty_LoopInfo = 0,
    /// How many beats later the track begins.
    kSequenceTrackProperty_OffsetTime = 1,
    /// Whether the track is silent.
    kSequenceTrackProperty_MuteStatus = 2,
    /// Whether only this track, and others like it, are heard.
    kSequenceTrackProperty_SoloStatus = 3,
    /// Whether the track is one of parameters' values.
    kSequenceTrackProperty_AutomatedParameters = 4,
    /// How many beats the track lasts, at least as long as its events.
    kSequenceTrackProperty_TrackLength = 5,
    /// The parts of a beat that a file of the sequence counts.
    kSequenceTrackProperty_TimeResolution = 6
};
#else

enum {
    /// How much of the end is repeated.
    kSequenceTrackProperty_LoopInfo = 0,
    /// How many beats later the track begins.
    kSequenceTrackProperty_OffsetTime = 1,
    /// Whether the track is silent.
    kSequenceTrackProperty_MuteStatus = 2,
    /// Whether only this track, and others like it, are heard.
    kSequenceTrackProperty_SoloStatus = 3,
    /// Whether the track is one of parameters' values.
    kSequenceTrackProperty_AutomatedParameters = 4,
    /// How many beats the track lasts, at least as long as its events.
    kSequenceTrackProperty_TrackLength = 5,
    /// The parts of a beat that a file of the sequence counts.
    kSequenceTrackProperty_TimeResolution = 6
};
#endif

/// How much of a track's end is repeated, and how often in all. 0 is for ever.
struct MusicTrackLoopInfo {
    MusicTimeStamp loopDuration;
    SInt32 numberOfLoops;
};
typedef struct MusicTrackLoopInfo MusicTrackLoopInfo;
/// Makes a player without a sequence.
extern OSStatus NewMusicPlayer(MusicPlayer _Nullable * _Nonnull outPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Stops a player and gets rid of it. The sequence stays.
extern OSStatus DisposeMusicPlayer(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Gives a player what to play, from the beginning.
extern OSStatus MusicPlayerSetSequence(MusicPlayer _Nonnull inPlayer, MusicSequence _Nullable inSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// What a player plays.
extern OSStatus MusicPlayerGetSequence(MusicPlayer _Nonnull inPlayer, MusicSequence _Nullable * _Nonnull outSequence) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
/// Goes to a beat. Controllers and the like from before it are caught up with.
extern OSStatus MusicPlayerSetTime(MusicPlayer _Nonnull inPlayer, MusicTimeStamp inTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// The beat that the player has come to.
extern OSStatus MusicPlayerGetTime(MusicPlayer _Nonnull inPlayer, MusicTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// When by the machine's time a beat is heard, while the player plays.
extern OSStatus MusicPlayerGetHostTimeForBeats(MusicPlayer _Nonnull inPlayer, MusicTimeStamp inBeats, UInt64 * _Nonnull outHostTime) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Which beat is heard at a time of the machine, while the player plays.
extern OSStatus MusicPlayerGetBeatsForHostTime(MusicPlayer _Nonnull inPlayer, UInt64 inHostTime, MusicTimeStamp * _Nonnull outBeats) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Gets everything ready, so that starting takes no time.
extern OSStatus MusicPlayerPreroll(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Begins to play where the player stands.
extern OSStatus MusicPlayerStart(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Stops, and keeps the place.
extern OSStatus MusicPlayerStop(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Whether the player plays, also after its last event.
extern OSStatus MusicPlayerIsPlaying(MusicPlayer _Nonnull inPlayer, Boolean * _Nonnull outIsPlaying) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Sets how fast it goes: 2 is twice as fast.
extern OSStatus MusicPlayerSetPlayRateScalar(MusicPlayer _Nonnull inPlayer, Float64 inScaleRate) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
/// How fast it goes.
extern OSStatus MusicPlayerGetPlayRateScalar(MusicPlayer _Nonnull inPlayer, Float64 * _Nonnull outScaleRate) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
/// Makes a sequence that has only the track for its tempo.
extern OSStatus NewMusicSequence(MusicSequence _Nullable * _Nonnull outSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Gets rid of a sequence that no player has.
extern OSStatus DisposeMusicSequence(MusicSequence _Nonnull inSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a track.
extern OSStatus MusicSequenceNewTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nullable * _Nonnull outTrack) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Takes a track away. The one for the tempo stays.
extern OSStatus MusicSequenceDisposeTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nonnull inTrack) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// How many tracks there are, without the one for the tempo.
extern OSStatus MusicSequenceGetTrackCount(MusicSequence _Nonnull inSequence, UInt32 * _Nonnull outNumberOfTracks) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// The track at a place.
extern OSStatus MusicSequenceGetIndTrack(MusicSequence _Nonnull inSequence, UInt32 inTrackIndex, MusicTrack _Nullable * _Nonnull outTrack) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// The place of a track.
extern OSStatus MusicSequenceGetTrackIndex(MusicSequence _Nonnull inSequence, MusicTrack _Nonnull inTrack, UInt32 * _Nonnull outTrackIndex) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// The track for tempos and meters.
extern OSStatus MusicSequenceGetTempoTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nullable * _Nonnull outTrack) API_AVAILABLE(macos(10.1), ios(5.0), watchos(2.0), tvos(9.0));
/// Has a graph play the sequence. Without one there is a usual graph.
extern OSStatus MusicSequenceSetAUGraph(MusicSequence _Nonnull inSequence, AUGraph _Nullable inGraph) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// The graph that plays the sequence.
extern OSStatus MusicSequenceGetAUGraph(MusicSequence _Nonnull inSequence, AUGraph _Nullable * _Nonnull outGraph) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Has all tracks sent by MIDI.
extern OSStatus MusicSequenceSetMIDIEndpoint(MusicSequence _Nonnull inSequence, MIDIEndpointRef inEndpoint) API_AVAILABLE(macos(10.1), ios(5.0), tvos(12.0)) API_UNAVAILABLE(watchos);
/// Sets what times are, before there are any tempos.
extern OSStatus MusicSequenceSetSequenceType(MusicSequence _Nonnull inSequence, MusicSequenceType inType) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// What times are.
extern OSStatus MusicSequenceGetSequenceType(MusicSequence _Nonnull inSequence, MusicSequenceType * _Nonnull outType) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds what is in a MIDI file.
extern OSStatus MusicSequenceFileLoad(MusicSequence _Nonnull inSequence, CFURLRef _Nonnull inFileRef, MusicSequenceFileTypeID inFileTypeHint, MusicSequenceLoadFlags inFlags) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds what is in the bytes of a MIDI file.
extern OSStatus MusicSequenceFileLoadData(MusicSequence _Nonnull inSequence, CFDataRef _Nonnull inData, MusicSequenceFileTypeID inFileTypeHint, MusicSequenceLoadFlags inFlags) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// Writes a MIDI file.
extern OSStatus MusicSequenceFileCreate(MusicSequence _Nonnull inSequence, CFURLRef _Nonnull inFileRef, MusicSequenceFileTypeID inFileType, MusicSequenceFileFlags inFlags, SInt16 inResolution) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// Makes the bytes of a MIDI file. The caller releases them.
extern OSStatus MusicSequenceFileCreateData(MusicSequence _Nonnull inSequence, MusicSequenceFileTypeID inFileType, MusicSequenceFileFlags inFlags, SInt16 inResolution, CFDataRef _Nullable * _Nonnull outData) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// Turns every track around, so that the last event comes first.
extern OSStatus MusicSequenceReverse(MusicSequence _Nonnull inSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// When a beat comes, by the tempos of the sequence.
extern OSStatus MusicSequenceGetSecondsForBeats(MusicSequence _Nonnull inSequence, MusicTimeStamp inBeats, Float64 * _Nonnull outSeconds) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Which beat comes at some second.
extern OSStatus MusicSequenceGetBeatsForSeconds(MusicSequence _Nonnull inSequence, Float64 inSeconds, MusicTimeStamp * _Nonnull outBeats) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Has a function told of the program's own events while they are played.
extern OSStatus MusicSequenceSetUserCallback(MusicSequence _Nonnull inSequence, MusicSequenceUserCallback _Nullable inCallback, void * _Nullable inClientData) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
/// A beat as a bar and a place in it.
extern OSStatus MusicSequenceBeatsToBarBeatTime(MusicSequence _Nonnull inSequence, MusicTimeStamp inBeats, UInt32 inSubbeatDivisor, CABarBeatTime * _Nonnull outBarBeatTime) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// A bar and a place in it as a beat.
extern OSStatus MusicSequenceBarBeatTimeToBeats(MusicSequence _Nonnull inSequence, const CABarBeatTime * _Nonnull inBarBeatTime, MusicTimeStamp * _Nonnull outBeats) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// The tempo, the meter, and what the names in the sequence say. The caller releases it.
extern CFDictionaryRef _Nonnull MusicSequenceGetInfoDictionary(MusicSequence _Nonnull inSequence) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
/// The sequence that a track belongs to.
extern OSStatus MusicTrackGetSequence(MusicTrack _Nonnull inTrack, MusicSequence _Nullable * _Nonnull outSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Has a unit of the graph play the track.
extern OSStatus MusicTrackSetDestNode(MusicTrack _Nonnull inTrack, AUNode inNode) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Has the track sent by MIDI.
extern OSStatus MusicTrackSetDestMIDIEndpoint(MusicTrack _Nonnull inTrack, MIDIEndpointRef inEndpoint) API_AVAILABLE(macos(10.1), ios(5.0), tvos(12.0)) API_UNAVAILABLE(watchos);
/// The unit that plays the track.
extern OSStatus MusicTrackGetDestNode(MusicTrack _Nonnull inTrack, AUNode * _Nonnull outNode) API_AVAILABLE(macos(10.1), ios(5.0), watchos(2.0), tvos(9.0));
/// Where the track is sent.
extern OSStatus MusicTrackGetDestMIDIEndpoint(MusicTrack _Nonnull inTrack, MIDIEndpointRef * _Nonnull outEndpoint) API_AVAILABLE(macos(10.1), ios(5.0), tvos(12.0)) API_UNAVAILABLE(watchos);
/// Gives a property of a track a value.
extern OSStatus MusicTrackSetProperty(MusicTrack _Nonnull inTrack, UInt32 inPropertyID, void * _Nonnull inData, UInt32 inLength) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Copies a property of a track out.
extern OSStatus MusicTrackGetProperty(MusicTrack _Nonnull inTrack, UInt32 inPropertyID, void * _Nonnull outData, UInt32 * _Nonnull ioLength) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Moves the events between two beats earlier or later.
extern OSStatus MusicTrackMoveEvents(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime, MusicTimeStamp inMoveTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Takes the events between two beats away.
extern OSStatus MusicTrackClear(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Takes the time between two beats away, so that what follows comes earlier.
extern OSStatus MusicTrackCut(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Copies the events between two beats into a track, where what follows makes room.
extern OSStatus MusicTrackCopyInsert(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nonnull inDestTrack, MusicTimeStamp inDestInsertTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Copies the events between two beats in among those of a track.
extern OSStatus MusicTrackMerge(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nonnull inDestTrack, MusicTimeStamp inDestInsertTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a note.
extern OSStatus MusicTrackNewMIDINoteEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDINoteMessage * _Nonnull inMessage) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a message to a channel.
extern OSStatus MusicTrackNewMIDIChannelEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIChannelMessage * _Nonnull inMessage) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds bytes that are sent as they are.
extern OSStatus MusicTrackNewMIDIRawDataEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIRawData * _Nonnull inRawData) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a note that can be between those of MIDI.
extern OSStatus MusicTrackNewExtendedNoteEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ExtendedNoteOnEvent * _Nonnull inInfo) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a value for a parameter.
extern OSStatus MusicTrackNewParameterEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ParameterEvent * _Nonnull inInfo) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a tempo to the track for them.
extern OSStatus MusicTrackNewExtendedTempoEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, Float64 inBPM) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds something that isn't played.
extern OSStatus MusicTrackNewMetaEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIMetaEvent * _Nonnull inMetaEvent) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds an event of the program's own.
extern OSStatus MusicTrackNewUserEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MusicEventUserData * _Nonnull inUserData) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Adds a setting for a unit.
extern OSStatus MusicTrackNewAUPresetEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const AUPresetEvent * _Nonnull inPresetEvent) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
/// Makes something that goes through a track, starting at its first event.
extern OSStatus NewMusicEventIterator(MusicTrack _Nonnull inTrack, MusicEventIterator _Nullable * _Nonnull outIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Gets rid of an iterator.
extern OSStatus DisposeMusicEventIterator(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Goes to the first event at or after a beat.
extern OSStatus MusicEventIteratorSeek(MusicEventIterator _Nonnull inIterator, MusicTimeStamp inTimeStamp) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Goes on by one event.
extern OSStatus MusicEventIteratorNextEvent(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Goes back by one event.
extern OSStatus MusicEventIteratorPreviousEvent(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// The beat, the type and the bytes of the event.
extern OSStatus MusicEventIteratorGetEventInfo(MusicEventIterator _Nonnull inIterator, MusicTimeStamp * _Nonnull outTimeStamp, MusicEventType * _Nonnull outEventType, const void * _Nullable * _Nonnull outEventData, UInt32 * _Nonnull outEventDataSize) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Puts another event in its place, at the same beat.
extern OSStatus MusicEventIteratorSetEventInfo(MusicEventIterator _Nonnull inIterator, MusicEventType inEventType, const void * _Nonnull inEventData) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
/// Moves the event to another beat.
extern OSStatus MusicEventIteratorSetEventTime(MusicEventIterator _Nonnull inIterator, MusicTimeStamp inTimeStamp) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Takes the event away.
extern OSStatus MusicEventIteratorDeleteEvent(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Whether there is an event before.
extern OSStatus MusicEventIteratorHasPreviousEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasPrevEvent) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Whether there is an event after.
extern OSStatus MusicEventIteratorHasNextEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasNextEvent) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Whether there is an event here, rather than the end.
extern OSStatus MusicEventIteratorHasCurrentEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasCurEvent) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceLoadSMFWithFlags(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inFileRef, MusicSequenceLoadFlags inFlags) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// Adds what is in the bytes of a MIDI file. MusicSequenceFileLoadData is its successor.
extern OSStatus MusicSequenceLoadSMFDataWithFlags(MusicSequence _Nonnull inSequence, CFDataRef _Nonnull inData, MusicSequenceLoadFlags inFlags) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MusicSequenceSaveMIDIFile(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inParentDirectory, CFStringRef _Nonnull inFileName, UInt16 inResolution, UInt32 inFlags) API_DEPRECATED("No longer supported.", macos(10.4, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// Makes the bytes of a MIDI file. MusicSequenceFileCreateData is its successor.
extern OSStatus MusicSequenceSaveSMFData(MusicSequence _Nonnull inSequence, CFDataRef _Nullable * _Nonnull outData, UInt16 inResolution) API_DEPRECATED("No longer supported.", macos(10.2, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// Makes a track from the events between two beats. It isn't added to the sequence.
extern OSStatus NewMusicTrackFrom(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nullable * _Nonnull outNewTrack) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);

enum {
    kMusicEventType_ExtendedControl = 2
};

/// A controller with a value of any size.
struct ExtendedControlEvent {
    MusicDeviceGroupID groupID;
    AudioUnitParameterID controlID;
    AudioUnitParameterValue value;
};
typedef struct ExtendedControlEvent ExtendedControlEvent;
/// Adds a controller with a value of any size.
extern OSStatus MusicTrackNewExtendedControlEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ExtendedControlEvent * _Nonnull inInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
