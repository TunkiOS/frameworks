#pragma once
#include <os/availability.h>
#include <AudioToolbox/AUComponent.h>

typedef UInt32 MusicDeviceInstrumentID;

#ifdef __cplusplus
extern "C" {
#endif

struct MusicDeviceStdNoteParams {
    UInt32 argCount;
    Float32 mPitch;
    Float32 mVelocity;
};
typedef struct MusicDeviceStdNoteParams MusicDeviceStdNoteParams;

struct NoteParamsControlValue {
    AudioUnitParameterID mID;
    AudioUnitParameterValue mValue;
};
typedef struct NoteParamsControlValue NoteParamsControlValue;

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
extern OSStatus MusicDeviceMIDIEvent(MusicDeviceComponent _Nonnull inUnit, UInt32 inStatus, UInt32 inData1, UInt32 inData2, UInt32 inOffsetSampleFrame) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicDeviceSysEx(MusicDeviceComponent _Nonnull inUnit, const UInt8 * _Nonnull inData, UInt32 inLength) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus MusicDeviceMIDIEventList(MusicDeviceComponent _Nonnull inUnit, UInt32 inOffsetSampleFrame, const struct MIDIEventList * _Nonnull evtList) API_AVAILABLE(macos(12), ios(15.0), tvos(15.0));
extern OSStatus MusicDeviceStartNote(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument, MusicDeviceGroupID inGroupID, NoteInstanceID * _Nonnull outNoteInstanceID, UInt32 inOffsetSampleFrame, const MusicDeviceNoteParams * _Nonnull inParams) API_AVAILABLE(macos(10.0), ios(5.0), watchos(2.0), tvos(9.0));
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
extern OSStatus MusicDevicePrepareInstrument(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus MusicDeviceReleaseInstrument(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument) API_DEPRECATED("No longer supported.", macos(10.0, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
