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
    /// What the clock counts by when it follows nobody.
    kCAClockProperty_InternalTimebase = 'intb',
    /// The device or unit whose time the clock counts by.
    kCAClockProperty_TimebaseSource = 'itbs',
    /// Whom the clock follows.
    kCAClockProperty_SyncMode = 'synm',
    /// The MIDI source that the clock follows.
    kCAClockProperty_SyncSource = 'syns',
    /// How many frames of film there are in a second.
    kCAClockProperty_SMPTEFormat = 'smpf',
    /// The time code, in seconds, at which the clock's time begins.
    kCAClockProperty_SMPTEOffset = 'smpo',
    /// Where beats are sent. It is kept, and none are.
    kCAClockProperty_MIDIClockDestinations = 'mbcd',
    /// Where time code is sent. It is kept, and none is.
    kCAClockProperty_MTCDestinations = 'mtcd',
    /// How long the clock goes on without the time code it follows.
    kCAClockProperty_MTCFreewheelTime = 'mtfw',
    /// The tempos, each with the beat it begins at.
    kCAClockProperty_TempoMap = 'tmpo',
    /// The meters, each with the beat it begins at.
    kCAClockProperty_MeterTrack = 'metr',
    /// What the clock is called.
    kCAClockProperty_Name = 'name',
    /// Whether the place in the song is sent along.
    kCAClockProperty_SendMIDISPP = 'mspp'
};
#else
typedef UInt32 CAClockPropertyID;

enum {
    /// What the clock counts by when it follows nobody.
    kCAClockProperty_InternalTimebase = 'intb',
    /// The device or unit whose time the clock counts by.
    kCAClockProperty_TimebaseSource = 'itbs',
    /// Whom the clock follows.
    kCAClockProperty_SyncMode = 'synm',
    /// The MIDI source that the clock follows.
    kCAClockProperty_SyncSource = 'syns',
    /// How many frames of film there are in a second.
    kCAClockProperty_SMPTEFormat = 'smpf',
    /// The time code, in seconds, at which the clock's time begins.
    kCAClockProperty_SMPTEOffset = 'smpo',
    /// Where beats are sent. It is kept, and none are.
    kCAClockProperty_MIDIClockDestinations = 'mbcd',
    /// Where time code is sent. It is kept, and none is.
    kCAClockProperty_MTCDestinations = 'mtcd',
    /// How long the clock goes on without the time code it follows.
    kCAClockProperty_MTCFreewheelTime = 'mtfw',
    /// The tempos, each with the beat it begins at.
    kCAClockProperty_TempoMap = 'tmpo',
    /// The meters, each with the beat it begins at.
    kCAClockProperty_MeterTrack = 'metr',
    /// What the clock is called.
    kCAClockProperty_Name = 'name',
    /// Whether the place in the song is sent along.
    kCAClockProperty_SendMIDISPP = 'mspp'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockTimebase : UInt32;
typedef enum CAClockTimebase CAClockTimebase;

enum CAClockTimebase : UInt32 {
    /// The time of the machine.
    kCAClockTimebase_HostTime = 'host',
    /// The samples of a device.
    kCAClockTimebase_AudioDevice = 'audi',
    /// The samples of an output unit.
    kCAClockTimebase_AudioOutputUnit = 'auou'
};
#else
typedef UInt32 CAClockTimebase;

enum {
    /// The time of the machine.
    kCAClockTimebase_HostTime = 'host',
    /// The samples of a device.
    kCAClockTimebase_AudioDevice = 'audi',
    /// The samples of an output unit.
    kCAClockTimebase_AudioOutputUnit = 'auou'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockSyncMode : UInt32;
typedef enum CAClockSyncMode CAClockSyncMode;

enum CAClockSyncMode : UInt32 {
    /// Nobody: the clock goes by itself.
    kCAClockSyncMode_Internal = 'intr',
    /// Beats that come by MIDI.
    kCAClockSyncMode_MIDIClockTransport = 'mclk',
    /// Time code that comes by MIDI.
    kCAClockSyncMode_MTCTransport = 'mmtc'
};
#else
typedef UInt32 CAClockSyncMode;

enum {
    /// Nobody: the clock goes by itself.
    kCAClockSyncMode_Internal = 'intr',
    /// Beats that come by MIDI.
    kCAClockSyncMode_MIDIClockTransport = 'mclk',
    /// Time code that comes by MIDI.
    kCAClockSyncMode_MTCTransport = 'mmtc'
};
#endif
typedef SMPTETimeType CAClockSMPTEFormat;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockMessage : UInt32;
typedef enum CAClockMessage CAClockMessage;

enum CAClockMessage : UInt32 {
    /// Another time was set.
    kCAClockMessage_StartTimeSet = 'stim',
    /// The clock began to go.
    kCAClockMessage_Started = 'strt',
    /// The clock stopped.
    kCAClockMessage_Stopped = 'stop',
    /// The clock waits for a start from outside.
    kCAClockMessage_Armed = 'armd',
    /// The clock doesn't wait any more.
    kCAClockMessage_Disarmed = 'darm',
    /// A property was set.
    kCAClockMessage_PropertyChanged = 'pchg',
    kCAClockMessage_WrongSMPTEFormat = 0x3f736d70
};
#else
typedef UInt32 CAClockMessage;

enum {
    /// Another time was set.
    kCAClockMessage_StartTimeSet = 'stim',
    /// The clock began to go.
    kCAClockMessage_Started = 'strt',
    /// The clock stopped.
    kCAClockMessage_Stopped = 'stop',
    /// The clock waits for a start from outside.
    kCAClockMessage_Armed = 'armd',
    /// The clock doesn't wait any more.
    kCAClockMessage_Disarmed = 'darm',
    /// A property was set.
    kCAClockMessage_PropertyChanged = 'pchg',
    kCAClockMessage_WrongSMPTEFormat = 0x3f736d70
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CAClockTimeFormat : UInt32;
typedef enum CAClockTimeFormat CAClockTimeFormat;

enum CAClockTimeFormat : UInt32 {
    /// The time of the machine.
    kCAClockTimeFormat_HostTime = 'host',
    /// Samples of the timebase.
    kCAClockTimeFormat_Samples = 'samp',
    /// Beats since the beginning of the music.
    kCAClockTimeFormat_Beats = 'beat',
    /// Seconds since the beginning of the music.
    kCAClockTimeFormat_Seconds = 'secs',
    /// Seconds of time code.
    kCAClockTimeFormat_SMPTESeconds = 'smps',
    /// Hours, minutes, seconds and frames.
    kCAClockTimeFormat_SMPTETime = 'smpt',
    /// The time of the machine in seconds.
    kCAClockTimeFormat_AbsoluteSeconds = 'asec'
};
#else
typedef UInt32 CAClockTimeFormat;

enum {
    /// The time of the machine.
    kCAClockTimeFormat_HostTime = 'host',
    /// Samples of the timebase.
    kCAClockTimeFormat_Samples = 'samp',
    /// Beats since the beginning of the music.
    kCAClockTimeFormat_Beats = 'beat',
    /// Seconds since the beginning of the music.
    kCAClockTimeFormat_Seconds = 'secs',
    /// Seconds of time code.
    kCAClockTimeFormat_SMPTESeconds = 'smps',
    /// Hours, minutes, seconds and frames.
    kCAClockTimeFormat_SMPTETime = 'smpt',
    /// The time of the machine in seconds.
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
/// Is told what a clock does.
typedef void (*CAClockListenerProc)(void * _Nonnull, CAClockMessage, const void * _Nonnull);

/// A time in one of the ways of counting it.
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

/// A tempo and the beat it begins at.
struct CATempoMapEntry {
    CAClockBeats beats;
    CAClockTempo tempoBPM;
};
typedef struct CATempoMapEntry CATempoMapEntry;

/// A meter and the beat it begins at.
struct CAMeterTrackEntry {
    CAClockBeats beats;
    UInt16 meterNumer;
    UInt16 meterDenom;
};
typedef struct CAMeterTrackEntry CAMeterTrackEntry;
/// Makes a clock that stands at 0.
extern OSStatus CAClockNew(UInt32 inReservedFlags, CAClockRef _Nullable * _Nonnull outCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Gets rid of a clock.
extern OSStatus CAClockDispose(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// How many bytes a property takes, and whether it can be set.
extern OSStatus CAClockGetPropertyInfo(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Copies the value of a property out.
extern OSStatus CAClockGetProperty(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Gives a property a value.
extern OSStatus CAClockSetProperty(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Has a function told what the clock does.
extern OSStatus CAClockAddListener(CAClockRef _Nonnull inCAClock, CAClockListenerProc _Nonnull inListenerProc, void * _Nonnull inUserData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Stops telling a function.
extern OSStatus CAClockRemoveListener(CAClockRef _Nonnull inCAClock, CAClockListenerProc _Nonnull inListenerProc, void * _Nonnull inUserData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Sets a clock that stands to another time.
extern OSStatus CAClockSetCurrentTime(CAClockRef _Nonnull inCAClock, const CAClockTime * _Nonnull inTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// What time it is by the clock.
extern OSStatus CAClockGetCurrentTime(CAClockRef _Nonnull inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime * _Nonnull outTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// The time at which the clock was started, or will be.
extern OSStatus CAClockGetStartTime(CAClockRef _Nonnull inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime * _Nonnull outTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Turns a time into another way of counting it.
extern OSStatus CAClockTranslateTime(CAClockRef _Nonnull inCAClock, const CAClockTime * _Nonnull inTime, CAClockTimeFormat inOutputTimeFormat, CAClockTime * _Nonnull outTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Lets the clock go.
extern OSStatus CAClockStart(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Stops the clock where it is.
extern OSStatus CAClockStop(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Has the clock wait for a start from outside.
extern OSStatus CAClockArm(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Ends that wait.
extern OSStatus CAClockDisarm(CAClockRef _Nonnull inCAClock) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Sets how fast the clock goes: 2 is twice as fast.
extern OSStatus CAClockSetPlayRate(CAClockRef _Nonnull inCAClock, Float64 inPlayRate) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// How fast the clock goes.
extern OSStatus CAClockGetPlayRate(CAClockRef _Nonnull inCAClock, Float64 * _Nonnull outPlayRate) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// The tempo now, and since when.
extern OSStatus CAClockGetCurrentTempo(CAClockRef _Nonnull inCAClock, CAClockTempo * _Nonnull outTempo, CAClockTime * _Nullable outTimestamp) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Changes the tempo while the clock goes. It ends when the clock stops.
extern OSStatus CAClockSetCurrentTempo(CAClockRef _Nonnull inCAClock, CAClockTempo inTempo, const CAClockTime * _Nullable inTimestamp) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Seconds as hours, minutes, seconds and frames.
extern OSStatus CAClockSecondsToSMPTETime(CAClockRef _Nonnull inCAClock, CAClockSeconds inSeconds, UInt16 inSubframeDivisor, SMPTETime * _Nonnull outSMPTETime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Hours, minutes, seconds and frames as seconds.
extern OSStatus CAClockSMPTETimeToSeconds(CAClockRef _Nonnull inCAClock, const SMPTETime * _Nonnull inSMPTETime, CAClockSeconds * _Nonnull outSeconds) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// A beat as a bar and a place in it.
extern OSStatus CAClockBeatsToBarBeatTime(CAClockRef _Nonnull inCAClock, CAClockBeats inBeats, UInt16 inSubbeatDivisor, CABarBeatTime * _Nonnull outBarBeatTime) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// A bar and a place in it as a beat.
extern OSStatus CAClockBarBeatTimeToBeats(CAClockRef _Nonnull inCAClock, const CABarBeatTime * _Nonnull inBarBeatTime, CAClockBeats * _Nonnull outBeats) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
/// Would give the clock MIDI to follow. The clock doesn't follow any.
extern OSStatus CAClockParseMIDI(CAClockRef _Nonnull inCAClock, const struct MIDIPacketList * _Nonnull inMIDIPacketList) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
