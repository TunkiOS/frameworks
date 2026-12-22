#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <AudioToolbox/MusicPlayer.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) CAClockPropertyID : UInt32;
typedef enum CAClockPropertyID CAClockPropertyID;

enum CAClockPropertyID : UInt32 {
    kCAClockProperty_InternalTimebase = 'intb',
    kCAClockProperty_TimebaseSource = 'itbs',
    kCAClockProperty_SyncMode = 'synm',
    kCAClockProperty_SyncSource = 'syns',
    kCAClockProperty_SMPTEFormat = 'smpf',
    kCAClockProperty_SMPTEOffset = 'smpo',
    kCAClockProperty_MIDIClockDestinations = 'mbcd',
    kCAClockProperty_MTCDestinations = 'mtcd',
    kCAClockProperty_MTCFreewheelTime = 'mtfw',
    kCAClockProperty_TempoMap = 'tmpo',
    kCAClockProperty_MeterTrack = 'metr',
    kCAClockProperty_Name = 'name',
    kCAClockProperty_SendMIDISPP = 'mspp'
};
#else
typedef UInt32 CAClockPropertyID;

enum {
    kCAClockProperty_InternalTimebase = 'intb',
    kCAClockProperty_TimebaseSource = 'itbs',
    kCAClockProperty_SyncMode = 'synm',
    kCAClockProperty_SyncSource = 'syns',
    kCAClockProperty_SMPTEFormat = 'smpf',
    kCAClockProperty_SMPTEOffset = 'smpo',
    kCAClockProperty_MIDIClockDestinations = 'mbcd',
    kCAClockProperty_MTCDestinations = 'mtcd',
    kCAClockProperty_MTCFreewheelTime = 'mtfw',
    kCAClockProperty_TempoMap = 'tmpo',
    kCAClockProperty_MeterTrack = 'metr',
    kCAClockProperty_Name = 'name',
    kCAClockProperty_SendMIDISPP = 'mspp'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockTimebase : UInt32;
typedef enum CAClockTimebase CAClockTimebase;

enum CAClockTimebase : UInt32 {
    kCAClockTimebase_HostTime = 'host',
    kCAClockTimebase_AudioDevice = 'audi',
    kCAClockTimebase_AudioOutputUnit = 'auou'
};
#else
typedef UInt32 CAClockTimebase;

enum {
    kCAClockTimebase_HostTime = 'host',
    kCAClockTimebase_AudioDevice = 'audi',
    kCAClockTimebase_AudioOutputUnit = 'auou'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockSyncMode : UInt32;
typedef enum CAClockSyncMode CAClockSyncMode;

enum CAClockSyncMode : UInt32 {
    kCAClockSyncMode_Internal = 'intr',
    kCAClockSyncMode_MIDIClockTransport = 'mclk',
    kCAClockSyncMode_MTCTransport = 'mmtc'
};
#else
typedef UInt32 CAClockSyncMode;

enum {
    kCAClockSyncMode_Internal = 'intr',
    kCAClockSyncMode_MIDIClockTransport = 'mclk',
    kCAClockSyncMode_MTCTransport = 'mmtc'
};
#endif
typedef SMPTETimeType CAClockSMPTEFormat;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockMessage : UInt32;
typedef enum CAClockMessage CAClockMessage;

enum CAClockMessage : UInt32 {
    kCAClockMessage_StartTimeSet = 'stim',
    kCAClockMessage_Started = 'strt',
    kCAClockMessage_Stopped = 'stop',
    kCAClockMessage_Armed = 'armd',
    kCAClockMessage_Disarmed = 'darm',
    kCAClockMessage_PropertyChanged = 'pchg',
    kCAClockMessage_WrongSMPTEFormat = 0x3f736d70
};
#else
typedef UInt32 CAClockMessage;

enum {
    kCAClockMessage_StartTimeSet = 'stim',
    kCAClockMessage_Started = 'strt',
    kCAClockMessage_Stopped = 'stop',
    kCAClockMessage_Armed = 'armd',
    kCAClockMessage_Disarmed = 'darm',
    kCAClockMessage_PropertyChanged = 'pchg',
    kCAClockMessage_WrongSMPTEFormat = 0x3f736d70
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockTimeFormat : UInt32;
typedef enum CAClockTimeFormat CAClockTimeFormat;

enum CAClockTimeFormat : UInt32 {
    kCAClockTimeFormat_HostTime = 'host',
    kCAClockTimeFormat_Samples = 'samp',
    kCAClockTimeFormat_Beats = 'beat',
    kCAClockTimeFormat_Seconds = 'secs',
    kCAClockTimeFormat_SMPTESeconds = 'smps',
    kCAClockTimeFormat_SMPTETime = 'smpt',
    kCAClockTimeFormat_AbsoluteSeconds = 'asec'
};
#else
typedef UInt32 CAClockTimeFormat;

enum {
    kCAClockTimeFormat_HostTime = 'host',
    kCAClockTimeFormat_Samples = 'samp',
    kCAClockTimeFormat_Beats = 'beat',
    kCAClockTimeFormat_Seconds = 'secs',
    kCAClockTimeFormat_SMPTESeconds = 'smps',
    kCAClockTimeFormat_SMPTETime = 'smpt',
    kCAClockTimeFormat_AbsoluteSeconds = 'asec'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kCAClock_UnknownPropertyError = -66816,
    kCAClock_InvalidPropertySizeError = -66815,
    kCAClock_InvalidTimeFormatError = -66814,
    kCAClock_InvalidSyncModeError = -66813,
    kCAClock_InvalidSyncSourceError = -66812,
    kCAClock_InvalidTimebaseError = -66811,
    kCAClock_InvalidTimebaseSourceError = -66810,
    kCAClock_InvalidSMPTEFormatError = -66809,
    kCAClock_InvalidSMPTEOffsetError = -66808,
    kCAClock_InvalidUnitError = -66807,
    kCAClock_InvalidPlayRateError = -66806,
    kCAClock_CannotSetTimeError = -66805
};
#else

enum {
    kCAClock_UnknownPropertyError = -66816,
    kCAClock_InvalidPropertySizeError = -66815,
    kCAClock_InvalidTimeFormatError = -66814,
    kCAClock_InvalidSyncModeError = -66813,
    kCAClock_InvalidSyncSourceError = -66812,
    kCAClock_InvalidTimebaseError = -66811,
    kCAClock_InvalidTimebaseSourceError = -66810,
    kCAClock_InvalidSMPTEFormatError = -66809,
    kCAClock_InvalidSMPTEOffsetError = -66808,
    kCAClock_InvalidUnitError = -66807,
    kCAClock_InvalidPlayRateError = -66806,
    kCAClock_CannotSetTimeError = -66805
};
#endif
struct OpaqueCAClock;
typedef struct OpaqueCAClock *CAClockRef;
typedef Float64 CAClockBeats;
typedef Float64 CAClockTempo;
typedef Float64 CAClockSamples;
typedef Float64 CAClockSeconds;
struct MIDIPacketList;
typedef void (*CAClockListenerProc)(void * _Nonnull, CAClockMessage, const void * _Nonnull);

struct CAClockTime {
    CAClockTimeFormat format;
    UInt32 reserved;
    union {
        UInt64 hostTime;
        CAClockSamples samples;
        CAClockBeats beats;
        CAClockSeconds seconds;
        SMPTETime smpte;
    } time;
};
typedef struct CAClockTime CAClockTime;

struct CATempoMapEntry {
    CAClockBeats beats;
    CAClockTempo tempoBPM;
};
typedef struct CATempoMapEntry CATempoMapEntry;

struct CAMeterTrackEntry {
    CAClockBeats beats;
    UInt16 meterNumer;
    UInt16 meterDenom;
};
typedef struct CAMeterTrackEntry CAMeterTrackEntry;
extern OSStatus CAClockNew(UInt32 inReservedFlags, CAClockRef _Nullable * _Nonnull outCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockDispose(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockGetPropertyInfo(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockGetProperty(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockSetProperty(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockAddListener(CAClockRef _Nonnull inCAClock, CAClockListenerProc _Nonnull inListenerProc, void * _Nonnull inUserData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockRemoveListener(CAClockRef _Nonnull inCAClock, CAClockListenerProc _Nonnull inListenerProc, void * _Nonnull inUserData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockSetCurrentTime(CAClockRef _Nonnull inCAClock, const CAClockTime * _Nonnull inTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockGetCurrentTime(CAClockRef _Nonnull inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime * _Nonnull outTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockGetStartTime(CAClockRef _Nonnull inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime * _Nonnull outTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockTranslateTime(CAClockRef _Nonnull inCAClock, const CAClockTime * _Nonnull inTime, CAClockTimeFormat inOutputTimeFormat, CAClockTime * _Nonnull outTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockStart(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockStop(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockArm(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockDisarm(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockSetPlayRate(CAClockRef _Nonnull inCAClock, Float64 inPlayRate) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockGetPlayRate(CAClockRef _Nonnull inCAClock, Float64 * _Nonnull outPlayRate) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockGetCurrentTempo(CAClockRef _Nonnull inCAClock, CAClockTempo * _Nonnull outTempo, CAClockTime * _Nullable outTimestamp) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockSetCurrentTempo(CAClockRef _Nonnull inCAClock, CAClockTempo inTempo, const CAClockTime * _Nullable inTimestamp) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockSecondsToSMPTETime(CAClockRef _Nonnull inCAClock, CAClockSeconds inSeconds, UInt16 inSubframeDivisor, SMPTETime * _Nonnull outSMPTETime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockSMPTETimeToSeconds(CAClockRef _Nonnull inCAClock, const SMPTETime * _Nonnull inSMPTETime, CAClockSeconds * _Nonnull outSeconds) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockBeatsToBarBeatTime(CAClockRef _Nonnull inCAClock, CAClockBeats inBeats, UInt16 inSubbeatDivisor, CABarBeatTime * _Nonnull outBarBeatTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockBarBeatTimeToBeats(CAClockRef _Nonnull inCAClock, const CABarBeatTime * _Nonnull inBarBeatTime, CAClockBeats * _Nonnull outBeats) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus CAClockParseMIDI(CAClockRef _Nonnull inCAClock, const struct MIDIPacketList * _Nonnull inMIDIPacketList) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
