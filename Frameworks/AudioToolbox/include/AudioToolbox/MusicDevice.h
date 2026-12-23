#pragma once
#include <os/availability.h>
#include <AudioToolbox/AUComponent.h>

typedef UInt32 MusicDeviceInstrumentID;

#ifdef __cplusplus
extern "C" {
#endif

/// A pitch and a loudness, both of which can lie between the notes of MIDI.
struct MusicDeviceStdNoteParams {
    UInt32 argCount;
    Float32 mPitch;
    Float32 mVelocity;
};
typedef struct MusicDeviceStdNoteParams MusicDeviceStdNoteParams;

/// A value that a note begins with.
struct NoteParamsControlValue {
    AudioUnitParameterID mID;
    AudioUnitParameterValue mValue;
};
typedef struct NoteParamsControlValue NoteParamsControlValue;

/// A pitch, a loudness, and any number of further values.
struct MusicDeviceNoteParams {
    UInt32 argCount;
    Float32 mPitch;
    Float32 mVelocity;
    NoteParamsControlValue mControls[1];
};
typedef struct MusicDeviceNoteParams MusicDeviceNoteParams;

enum {
    kMusicNoteEvent_UseGroupInstrument = 4294967295U,
    kMusicNoteEvent_Unused = 4294967295U
};
typedef UInt32 MusicDeviceGroupID;
typedef UInt32 NoteInstanceID;
typedef AudioComponentInstance MusicDeviceComponent;
typedef struct MIDIEventList MIDIEventList;
/// Gives an instrument a message of up to three bytes.
extern OSStatus MusicDeviceMIDIEvent(MusicDeviceComponent _Nonnull inUnit, UInt32 inStatus, UInt32 inData1, UInt32 inData2, UInt32 inOffsetSampleFrame) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Gives an instrument a message of any length.
extern OSStatus MusicDeviceSysEx(MusicDeviceComponent _Nonnull inUnit, const UInt8 * _Nonnull inData, UInt32 inLength) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicDeviceMIDIEventList(MusicDeviceComponent _Nonnull inUnit, UInt32 inOffsetSampleFrame, const struct MIDIEventList * _Nonnull evtList) API_AVAILABLE(macos(12), ios(15.0), tvos(15.0));
/// Starts a note, which can be between those of MIDI, and says how to stop it.
extern OSStatus MusicDeviceStartNote(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument, MusicDeviceGroupID inGroupID, NoteInstanceID * _Nonnull outNoteInstanceID, UInt32 inOffsetSampleFrame, const MusicDeviceNoteParams * _Nonnull inParams) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
/// Stops a note that MusicDeviceStartNote began.
extern OSStatus MusicDeviceStopNote(MusicDeviceComponent _Nonnull inUnit, MusicDeviceGroupID inGroupID, NoteInstanceID inNoteInstanceID, UInt32 inOffsetSampleFrame) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));

enum {
    kMusicDeviceRange = 256,
    kMusicDeviceMIDIEventSelect = 257,
    kMusicDeviceSysExSelect = 258,
    kMusicDevicePrepareInstrumentSelect = 259,
    kMusicDeviceReleaseInstrumentSelect = 260,
    kMusicDeviceStartNoteSelect = 261,
    kMusicDeviceStopNoteSelect = 262,
    kMusicDeviceMIDIEventListSelect = 263
};
typedef OSStatus (*MusicDeviceMIDIEventProc)(void * _Nonnull, UInt32, UInt32, UInt32, UInt32) __attribute__((nonblocking));
typedef OSStatus (*MusicDeviceSysExProc)(void * _Nonnull, const UInt8 * _Nonnull, UInt32) __attribute__((nonblocking));
typedef OSStatus (*MusicDeviceStartNoteProc)(void * _Nonnull, MusicDeviceInstrumentID, MusicDeviceGroupID, NoteInstanceID * _Nonnull, UInt32, const MusicDeviceNoteParams * _Nonnull) __attribute__((nonblocking));
typedef OSStatus (*MusicDeviceStopNoteProc)(void * _Nonnull, MusicDeviceGroupID, NoteInstanceID, UInt32) __attribute__((nonblocking));
/// Would load an instrument. There is nothing to be loaded here.
extern OSStatus MusicDevicePrepareInstrument(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
/// Would let go of an instrument. There is nothing to be let go here.
extern OSStatus MusicDeviceReleaseInstrument(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
