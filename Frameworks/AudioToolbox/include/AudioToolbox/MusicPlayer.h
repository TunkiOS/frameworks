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
    kMusicEventType_NULL = 0,
    kMusicEventType_ExtendedNote = 1,
    kMusicEventType_ExtendedTempo = 3,
    kMusicEventType_User = 4,
    kMusicEventType_Meta = 5,
    kMusicEventType_MIDINoteMessage = 6,
    kMusicEventType_MIDIChannelMessage = 7,
    kMusicEventType_MIDIRawData = 8,
    kMusicEventType_Parameter = 9,
    kMusicEventType_AUPreset = 10
};
#else

enum {
    kMusicEventType_NULL = 0,
    kMusicEventType_ExtendedNote = 1,
    kMusicEventType_ExtendedTempo = 3,
    kMusicEventType_User = 4,
    kMusicEventType_Meta = 5,
    kMusicEventType_MIDINoteMessage = 6,
    kMusicEventType_MIDIChannelMessage = 7,
    kMusicEventType_MIDIRawData = 8,
    kMusicEventType_Parameter = 9,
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
    kMusicSequenceType_Beats = 'beat',
    kMusicSequenceType_Seconds = 'secs',
    kMusicSequenceType_Samples = 'samp'
};
#else
typedef UInt32 MusicSequenceType;

enum {
    kMusicSequenceType_Beats = 'beat',
    kMusicSequenceType_Seconds = 'secs',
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

struct MIDINoteMessage {
    UInt8 channel;
    UInt8 note;
    UInt8 velocity;
    UInt8 releaseVelocity;
    Float32 duration;
};
typedef struct MIDINoteMessage MIDINoteMessage;

struct MIDIChannelMessage {
    UInt8 status;
    UInt8 data1;
    UInt8 data2;
    UInt8 reserved;
};
typedef struct MIDIChannelMessage MIDIChannelMessage;

struct MIDIRawData {
    UInt32 length;
    UInt8 data[1];
};
typedef struct MIDIRawData MIDIRawData;

struct MIDIMetaEvent {
    UInt8 metaEventType;
    UInt8 unused1;
    UInt8 unused2;
    UInt8 unused3;
    UInt32 dataLength;
    UInt8 data[1];
};
typedef struct MIDIMetaEvent MIDIMetaEvent;

struct MusicEventUserData {
    UInt32 length;
    UInt8 data[1];
};
typedef struct MusicEventUserData MusicEventUserData;

struct ExtendedNoteOnEvent {
    MusicDeviceInstrumentID instrumentID;
    MusicDeviceGroupID groupID;
    Float32 duration;
    MusicDeviceNoteParams extendedParams;
};
typedef struct ExtendedNoteOnEvent ExtendedNoteOnEvent;

struct ParameterEvent {
    AudioUnitParameterID parameterID;
    AudioUnitScope scope;
    AudioUnitElement element;
    AudioUnitParameterValue value;
};
typedef struct ParameterEvent ParameterEvent;

struct ExtendedTempoEvent {
    Float64 bpm;
};
typedef struct ExtendedTempoEvent ExtendedTempoEvent;

struct AUPresetEvent {
    AudioUnitScope scope;
    AudioUnitElement element;
    CFPropertyListRef _Nonnull preset;
};
typedef struct AUPresetEvent AUPresetEvent;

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
    kSequenceTrackProperty_LoopInfo = 0,
    kSequenceTrackProperty_OffsetTime = 1,
    kSequenceTrackProperty_MuteStatus = 2,
    kSequenceTrackProperty_SoloStatus = 3,
    kSequenceTrackProperty_AutomatedParameters = 4,
    kSequenceTrackProperty_TrackLength = 5,
    kSequenceTrackProperty_TimeResolution = 6
};
#else

enum {
    kSequenceTrackProperty_LoopInfo = 0,
    kSequenceTrackProperty_OffsetTime = 1,
    kSequenceTrackProperty_MuteStatus = 2,
    kSequenceTrackProperty_SoloStatus = 3,
    kSequenceTrackProperty_AutomatedParameters = 4,
    kSequenceTrackProperty_TrackLength = 5,
    kSequenceTrackProperty_TimeResolution = 6
};
#endif

struct MusicTrackLoopInfo {
    MusicTimeStamp loopDuration;
    SInt32 numberOfLoops;
};
typedef struct MusicTrackLoopInfo MusicTrackLoopInfo;
extern OSStatus NewMusicPlayer(MusicPlayer _Nullable * _Nonnull outPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus DisposeMusicPlayer(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerSetSequence(MusicPlayer _Nonnull inPlayer, MusicSequence _Nullable inSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerGetSequence(MusicPlayer _Nonnull inPlayer, MusicSequence _Nullable * _Nonnull outSequence) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerSetTime(MusicPlayer _Nonnull inPlayer, MusicTimeStamp inTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerGetTime(MusicPlayer _Nonnull inPlayer, MusicTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerGetHostTimeForBeats(MusicPlayer _Nonnull inPlayer, MusicTimeStamp inBeats, UInt64 * _Nonnull outHostTime) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerGetBeatsForHostTime(MusicPlayer _Nonnull inPlayer, UInt64 inHostTime, MusicTimeStamp * _Nonnull outBeats) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerPreroll(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerStart(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerStop(MusicPlayer _Nonnull inPlayer) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerIsPlaying(MusicPlayer _Nonnull inPlayer, Boolean * _Nonnull outIsPlaying) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerSetPlayRateScalar(MusicPlayer _Nonnull inPlayer, Float64 inScaleRate) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicPlayerGetPlayRateScalar(MusicPlayer _Nonnull inPlayer, Float64 * _Nonnull outScaleRate) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus NewMusicSequence(MusicSequence _Nullable * _Nonnull outSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus DisposeMusicSequence(MusicSequence _Nonnull inSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceNewTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nullable * _Nonnull outTrack) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceDisposeTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nonnull inTrack) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetTrackCount(MusicSequence _Nonnull inSequence, UInt32 * _Nonnull outNumberOfTracks) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetIndTrack(MusicSequence _Nonnull inSequence, UInt32 inTrackIndex, MusicTrack _Nullable * _Nonnull outTrack) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetTrackIndex(MusicSequence _Nonnull inSequence, MusicTrack _Nonnull inTrack, UInt32 * _Nonnull outTrackIndex) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetTempoTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nullable * _Nonnull outTrack) API_AVAILABLE(macos(10.1), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceSetAUGraph(MusicSequence _Nonnull inSequence, AUGraph _Nullable inGraph) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetAUGraph(MusicSequence _Nonnull inSequence, AUGraph _Nullable * _Nonnull outGraph) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceSetMIDIEndpoint(MusicSequence _Nonnull inSequence, MIDIEndpointRef inEndpoint) API_AVAILABLE(macos(10.1), ios(5.0), tvos(12.0)) API_UNAVAILABLE(watchos);
extern OSStatus MusicSequenceSetSequenceType(MusicSequence _Nonnull inSequence, MusicSequenceType inType) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetSequenceType(MusicSequence _Nonnull inSequence, MusicSequenceType * _Nonnull outType) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceFileLoad(MusicSequence _Nonnull inSequence, CFURLRef _Nonnull inFileRef, MusicSequenceFileTypeID inFileTypeHint, MusicSequenceLoadFlags inFlags) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceFileLoadData(MusicSequence _Nonnull inSequence, CFDataRef _Nonnull inData, MusicSequenceFileTypeID inFileTypeHint, MusicSequenceLoadFlags inFlags) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceFileCreate(MusicSequence _Nonnull inSequence, CFURLRef _Nonnull inFileRef, MusicSequenceFileTypeID inFileType, MusicSequenceFileFlags inFlags, SInt16 inResolution) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceFileCreateData(MusicSequence _Nonnull inSequence, MusicSequenceFileTypeID inFileType, MusicSequenceFileFlags inFlags, SInt16 inResolution, CFDataRef _Nullable * _Nonnull outData) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceReverse(MusicSequence _Nonnull inSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetSecondsForBeats(MusicSequence _Nonnull inSequence, MusicTimeStamp inBeats, Float64 * _Nonnull outSeconds) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceGetBeatsForSeconds(MusicSequence _Nonnull inSequence, Float64 inSeconds, MusicTimeStamp * _Nonnull outBeats) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceSetUserCallback(MusicSequence _Nonnull inSequence, MusicSequenceUserCallback _Nullable inCallback, void * _Nullable inClientData) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceBeatsToBarBeatTime(MusicSequence _Nonnull inSequence, MusicTimeStamp inBeats, UInt32 inSubbeatDivisor, CABarBeatTime * _Nonnull outBarBeatTime) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceBarBeatTimeToBeats(MusicSequence _Nonnull inSequence, const CABarBeatTime * _Nonnull inBarBeatTime, MusicTimeStamp * _Nonnull outBeats) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern CFDictionaryRef _Nonnull MusicSequenceGetInfoDictionary(MusicSequence _Nonnull inSequence) API_AVAILABLE(macos(10.5), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackGetSequence(MusicTrack _Nonnull inTrack, MusicSequence _Nullable * _Nonnull outSequence) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackSetDestNode(MusicTrack _Nonnull inTrack, AUNode inNode) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackSetDestMIDIEndpoint(MusicTrack _Nonnull inTrack, MIDIEndpointRef inEndpoint) API_AVAILABLE(macos(10.1), ios(5.0), tvos(12.0)) API_UNAVAILABLE(watchos);
extern OSStatus MusicTrackGetDestNode(MusicTrack _Nonnull inTrack, AUNode * _Nonnull outNode) API_AVAILABLE(macos(10.1), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackGetDestMIDIEndpoint(MusicTrack _Nonnull inTrack, MIDIEndpointRef * _Nonnull outEndpoint) API_AVAILABLE(macos(10.1), ios(5.0), tvos(12.0)) API_UNAVAILABLE(watchos);
extern OSStatus MusicTrackSetProperty(MusicTrack _Nonnull inTrack, UInt32 inPropertyID, void * _Nonnull inData, UInt32 inLength) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackGetProperty(MusicTrack _Nonnull inTrack, UInt32 inPropertyID, void * _Nonnull outData, UInt32 * _Nonnull ioLength) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackMoveEvents(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime, MusicTimeStamp inMoveTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackClear(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackCut(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackCopyInsert(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nonnull inDestTrack, MusicTimeStamp inDestInsertTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackMerge(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nonnull inDestTrack, MusicTimeStamp inDestInsertTime) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewMIDINoteEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDINoteMessage * _Nonnull inMessage) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewMIDIChannelEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIChannelMessage * _Nonnull inMessage) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewMIDIRawDataEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIRawData * _Nonnull inRawData) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewExtendedNoteEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ExtendedNoteOnEvent * _Nonnull inInfo) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewParameterEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ParameterEvent * _Nonnull inInfo) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewExtendedTempoEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, Float64 inBPM) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewMetaEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIMetaEvent * _Nonnull inMetaEvent) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewUserEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MusicEventUserData * _Nonnull inUserData) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicTrackNewAUPresetEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const AUPresetEvent * _Nonnull inPresetEvent) API_AVAILABLE(macos(10.3), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus NewMusicEventIterator(MusicTrack _Nonnull inTrack, MusicEventIterator _Nullable * _Nonnull outIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus DisposeMusicEventIterator(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorSeek(MusicEventIterator _Nonnull inIterator, MusicTimeStamp inTimeStamp) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorNextEvent(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorPreviousEvent(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorGetEventInfo(MusicEventIterator _Nonnull inIterator, MusicTimeStamp * _Nonnull outTimeStamp, MusicEventType * _Nonnull outEventType, const void * _Nullable * _Nonnull outEventData, UInt32 * _Nonnull outEventDataSize) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorSetEventInfo(MusicEventIterator _Nonnull inIterator, MusicEventType inEventType, const void * _Nonnull inEventData) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorSetEventTime(MusicEventIterator _Nonnull inIterator, MusicTimeStamp inTimeStamp) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorDeleteEvent(MusicEventIterator _Nonnull inIterator) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorHasPreviousEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasPrevEvent) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorHasNextEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasNextEvent) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicEventIteratorHasCurrentEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasCurEvent) API_AVAILABLE(macos(10.2), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicSequenceLoadSMFWithFlags(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inFileRef, MusicSequenceLoadFlags inFlags) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MusicSequenceLoadSMFDataWithFlags(MusicSequence _Nonnull inSequence, CFDataRef _Nonnull inData, MusicSequenceLoadFlags inFlags) API_DEPRECATED("No longer supported.", macos(10.3, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MusicSequenceSaveMIDIFile(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inParentDirectory, CFStringRef _Nonnull inFileName, UInt16 inResolution, UInt32 inFlags) API_DEPRECATED("No longer supported.", macos(10.4, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MusicSequenceSaveSMFData(MusicSequence _Nonnull inSequence, CFDataRef _Nullable * _Nonnull outData, UInt16 inResolution) API_DEPRECATED("No longer supported.", macos(10.2, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus NewMusicTrackFrom(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nullable * _Nonnull outNewTrack) API_DEPRECATED("No longer supported.", macos(10.0, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);

enum {
    kMusicEventType_ExtendedControl = 2
};

struct ExtendedControlEvent {
    MusicDeviceGroupID groupID;
    AudioUnitParameterID controlID;
    AudioUnitParameterValue value;
};
typedef struct ExtendedControlEvent ExtendedControlEvent;
extern OSStatus MusicTrackNewExtendedControlEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ExtendedControlEvent * _Nonnull inInfo) API_DEPRECATED("No longer supported.", macos(10.0, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
