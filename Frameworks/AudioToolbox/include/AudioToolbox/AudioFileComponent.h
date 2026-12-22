#pragma once
#include <os/availability.h>
#include <AudioToolbox/AudioComponent.h>
#include <AudioToolbox/AudioFile.h>

typedef AudioComponentInstance AudioFileComponent;
typedef UInt32 AudioFileComponentPropertyID;

#ifdef __cplusplus
extern "C" {
#endif

extern OSStatus AudioFileComponentCreateURL(AudioFileComponent _Nonnull inComponent, CFURLRef _Nonnull inFileRef, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentOpenURL(AudioFileComponent _Nonnull inComponent, CFURLRef _Nonnull inFileRef, SInt8 inPermissions, int inFileDescriptor) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentOpenWithCallbacks(AudioFileComponent _Nonnull inComponent, void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentInitializeWithCallbacks(AudioFileComponent _Nonnull inComponent, void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc, UInt32 inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentCloseFile(AudioFileComponent _Nonnull inComponent) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentOptimize(AudioFileComponent _Nonnull inComponent) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentReadBytes(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, void * _Nonnull outBuffer) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentWriteBytes(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, const void * _Nonnull inBuffer) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentReadPackets(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, UInt32 * _Nonnull outNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nonnull outBuffer) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentReadPacketData(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, UInt32 * _Nonnull ioNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nonnull outBuffer) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentWritePackets(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetPropertyInfo(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 * _Nullable outPropertySize, UInt32 * _Nullable outWritable) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetProperty(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentSetProperty(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentCountUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 * _Nonnull outNumberItems) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetUserDataSize(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull outUserDataSize) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetUserDataSize64(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt64 * _Nonnull outUserDataSize) API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetUserDataAtOffset(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, SInt64 inOffset, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentSetUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 inUserDataSize, const void * _Nonnull inUserData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentRemoveUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentExtensionIsThisFormat(AudioFileComponent _Nonnull inComponent, CFStringRef _Nonnull inExtension, UInt32 * _Nonnull outResult) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentFileDataIsThisFormat(AudioFileComponent _Nonnull inComponent, UInt32 inDataByteSize, const void * _Nonnull inData, UInt32 * _Nonnull outResult) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentFileIsThisFormat(AudioFileComponent _Nonnull inComponent, SInt16 inFileRefNum, UInt32 * _Nonnull outResult) API_DEPRECATED("No longer supported.", macos(10.4, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentDataIsThisFormat(AudioFileComponent _Nonnull inComponent, void * _Nullable inClientData, AudioFile_ReadProc _Nullable inReadFunc, AudioFile_WriteProc _Nullable inWriteFunc, AudioFile_GetSizeProc _Nullable inGetSizeFunc, AudioFile_SetSizeProc _Nullable inSetSizeFunc, UInt32 * _Nonnull outResult) API_DEPRECATED("No longer supported.", macos(10.4, 10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetGlobalInfoSize(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull outPropertySize) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentGetGlobalInfo(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, watchos, tvos);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioFilePropertyID {
    kAudioFileComponent_CanRead = 'cnrd',
    kAudioFileComponent_CanWrite = 'cnwr',
    kAudioFileComponent_FileTypeName = 'ftnm',
    kAudioFileComponent_UTIsForType = 'futi',
    kAudioFileComponent_MIMETypesForType = 'fmim',
    kAudioFileComponent_ExtensionsForType = 'fext',
    kAudioFileComponent_AvailableFormatIDs = 'fmid',
    kAudioFileComponent_AvailableStreamDescriptionsForFormat = 'sdid',
    kAudioFileComponent_FastDispatchTable = 'fdft',
    kAudioFileComponent_HFSTypeCodesForType = 'fhfs'
};
#else

enum {
    kAudioFileComponent_CanRead = 'cnrd',
    kAudioFileComponent_CanWrite = 'cnwr',
    kAudioFileComponent_FileTypeName = 'ftnm',
    kAudioFileComponent_UTIsForType = 'futi',
    kAudioFileComponent_MIMETypesForType = 'fmim',
    kAudioFileComponent_ExtensionsForType = 'fext',
    kAudioFileComponent_AvailableFormatIDs = 'fmid',
    kAudioFileComponent_AvailableStreamDescriptionsForFormat = 'sdid',
    kAudioFileComponent_FastDispatchTable = 'fdft',
    kAudioFileComponent_HFSTypeCodesForType = 'fhfs'
};
#endif

enum {
    kAudioFileCreateSelect = 1,
    kAudioFileOpenSelect = 2,
    kAudioFileInitializeSelect = 3,
    kAudioFileOpenWithCallbacksSelect = 4,
    kAudioFileInitializeWithCallbacksSelect = 5,
    kAudioFileCloseSelect = 6,
    kAudioFileOptimizeSelect = 7,
    kAudioFileReadBytesSelect = 8,
    kAudioFileWriteBytesSelect = 9,
    kAudioFileReadPacketsSelect = 10,
    kAudioFileWritePacketsSelect = 11,
    kAudioFileGetPropertyInfoSelect = 12,
    kAudioFileGetPropertySelect = 13,
    kAudioFileSetPropertySelect = 14,
    kAudioFileExtensionIsThisFormatSelect = 15,
    kAudioFileFileIsThisFormatSelect = 16,
    kAudioFileDataIsThisFormatSelect = 17,
    kAudioFileGetGlobalInfoSizeSelect = 18,
    kAudioFileGetGlobalInfoSelect = 19,
    kAudioFileCountUserDataSelect = 20,
    kAudioFileGetUserDataSizeSelect = 21,
    kAudioFileGetUserDataSelect = 22,
    kAudioFileSetUserDataSelect = 23,
    kAudioFileRemoveUserDataSelect = 24,
    kAudioFileCreateURLSelect = 25,
    kAudioFileOpenURLSelect = 26,
    kAudioFileFileDataIsThisFormatSelect = 27,
    kAudioFileReadPacketDataSelect = 28,
    kAudioFileGetUserDataSize64Select = 29,
    kAudioFileGetUserDataAtOffsetSelect = 30
};
typedef OSStatus (*ReadBytesFDF)(void * _Nonnull, Boolean, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*WriteBytesFDF)(void * _Nonnull, Boolean, SInt64, UInt32 * _Nonnull, const void * _Nonnull);
typedef OSStatus (*ReadPacketsFDF)(void * _Nonnull, Boolean, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nullable, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*ReadPacketDataFDF)(void * _Nonnull, Boolean, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nullable, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*WritePacketsFDF)(void * _Nonnull, Boolean, UInt32, const AudioStreamPacketDescription * _Nullable, SInt64, UInt32 * _Nonnull, const void * _Nonnull);
typedef OSStatus (*GetPropertyInfoFDF)(void * _Nonnull, AudioFilePropertyID, UInt32 * _Nullable, UInt32 * _Nullable);
typedef OSStatus (*GetPropertyFDF)(void * _Nonnull, AudioFilePropertyID, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*SetPropertyFDF)(void * _Nonnull, AudioFilePropertyID, UInt32, const void * _Nonnull);
typedef OSStatus (*CountUserDataFDF)(void * _Nonnull, UInt32, UInt32 * _Nonnull);
typedef OSStatus (*GetUserDataSizeFDF)(void * _Nonnull, UInt32, UInt32, UInt32 * _Nonnull);
typedef OSStatus (*GetUserDataFDF)(void * _Nonnull, UInt32, UInt32, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*SetUserDataFDF)(void * _Nonnull, UInt32, UInt32, UInt32, const void * _Nonnull);

struct AudioFileFDFTable {
    void * _Nonnull mComponentStorage;
    ReadBytesFDF _Nonnull mReadBytesFDF;
    WriteBytesFDF _Nonnull mWriteBytesFDF;
    ReadPacketsFDF _Nonnull mReadPacketsFDF;
    WritePacketsFDF _Nonnull mWritePacketsFDF;
    GetPropertyInfoFDF _Nonnull mGetPropertyInfoFDF;
    GetPropertyFDF _Nonnull mGetPropertyFDF;
    SetPropertyFDF _Nonnull mSetPropertyFDF;
    CountUserDataFDF _Nonnull mCountUserDataFDF;
    GetUserDataSizeFDF _Nonnull mGetUserDataSizeFDF;
    GetUserDataFDF _Nonnull mGetUserDataFDF;
    SetUserDataFDF _Nonnull mSetUserDataFDF;
};
typedef struct AudioFileFDFTable AudioFileFDFTable API_DEPRECATED("No longer supported.", macos(10.4, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);

struct AudioFileFDFTableExtended {
    void * _Nonnull mComponentStorage;
    ReadBytesFDF _Nonnull mReadBytesFDF;
    WriteBytesFDF _Nonnull mWriteBytesFDF;
    ReadPacketsFDF _Nonnull mReadPacketsFDF;
    WritePacketsFDF _Nonnull mWritePacketsFDF;
    GetPropertyInfoFDF _Nonnull mGetPropertyInfoFDF;
    GetPropertyFDF _Nonnull mGetPropertyFDF;
    SetPropertyFDF _Nonnull mSetPropertyFDF;
    CountUserDataFDF _Nonnull mCountUserDataFDF;
    GetUserDataSizeFDF _Nonnull mGetUserDataSizeFDF;
    GetUserDataFDF _Nonnull mGetUserDataFDF;
    SetUserDataFDF _Nonnull mSetUserDataFDF;
    ReadPacketDataFDF _Nonnull mReadPacketDataFDF;
};
typedef struct AudioFileFDFTableExtended AudioFileFDFTableExtended API_DEPRECATED("No longer supported.", macos(10.4, 10.7)) API_UNAVAILABLE(ios, watchos, tvos);
struct FSRef;
extern OSStatus AudioFileComponentCreate(AudioFileComponent _Nonnull inComponent, const struct FSRef * _Nonnull inParentRef, CFStringRef _Nonnull inFileName, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags, struct FSRef * _Nonnull outNewFileRef) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentInitialize(AudioFileComponent _Nonnull inComponent, const struct FSRef * _Nonnull inFileRef, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
extern OSStatus AudioFileComponentOpenFile(AudioFileComponent _Nonnull inComponent, const struct FSRef * _Nonnull inFileRef, SInt8 inPermissions, SInt16 inRefNum) API_DEPRECATED("No longer supported.", macos(10.4, 10.6)) API_UNAVAILABLE(ios, watchos, tvos);
typedef OSStatus (*AudioFileComponentCreateURLProc)(void * _Nonnull, CFURLRef _Nonnull, const AudioStreamBasicDescription * _Nonnull, UInt32);
typedef OSStatus (*AudioFileComponentOpenURLProc)(void * _Nonnull, CFURLRef _Nonnull, SInt8, int);
typedef OSStatus (*AudioFileComponentOpenWithCallbacksProc)(void * _Nonnull, void * _Nonnull, AudioFile_ReadProc _Nonnull, AudioFile_WriteProc _Nonnull, AudioFile_GetSizeProc _Nonnull, AudioFile_SetSizeProc _Nonnull);
typedef OSStatus (*AudioFileComponentInitializeWithCallbacksProc)(void * _Nonnull, void * _Nonnull, AudioFile_ReadProc _Nonnull, AudioFile_WriteProc _Nonnull, AudioFile_GetSizeProc _Nonnull, AudioFile_SetSizeProc _Nonnull, UInt32, const AudioStreamBasicDescription * _Nonnull, UInt32);
typedef OSStatus (*AudioFileComponentCloseProc)(void * _Nonnull);
typedef OSStatus (*AudioFileComponentOptimizeProc)(void * _Nonnull);
typedef OSStatus (*AudioFileComponentReadBytesProc)(void * _Nonnull, Boolean, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioFileComponentWriteBytesProc)(void * _Nonnull, Boolean, SInt64, UInt32 * _Nonnull, const void * _Nonnull);
typedef OSStatus (*AudioFileComponentReadPacketsProc)(void * _Nonnull, Boolean, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nullable, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioFileComponentReadPacketDataProc)(void * _Nonnull, Boolean, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nullable, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioFileComponentWritePacketsProc)(void * _Nonnull, Boolean, UInt32, const AudioStreamPacketDescription * _Nullable, SInt64, UInt32 * _Nonnull, const void * _Nonnull);
typedef OSStatus (*AudioFileComponentGetPropertyInfoProc)(void * _Nonnull, AudioFileComponentPropertyID, UInt32 * _Nullable, UInt32 * _Nullable);
typedef OSStatus (*AudioFileComponentGetPropertyProc)(void * _Nonnull, AudioFileComponentPropertyID, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioFileComponentSetPropertyProc)(void * _Nonnull, AudioFileComponentPropertyID, UInt32, const void * _Nonnull);
typedef OSStatus (*AudioFileComponentCountUserDataProc)(void * _Nonnull, UInt32, UInt32 * _Nonnull);
typedef OSStatus (*AudioFileComponentGetUserDataSizeProc)(void * _Nonnull, UInt32, UInt32, UInt32 * _Nonnull);
typedef OSStatus (*AudioFileComponentGetUserDataSize64Proc)(void * _Nonnull, UInt32, UInt32, UInt64 * _Nonnull);
typedef OSStatus (*AudioFileComponentGetUserDataProc)(void * _Nonnull, UInt32, UInt32, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioFileComponentGetUserDataAtOffsetProc)(void * _Nonnull, UInt32, UInt32, SInt64, UInt32 * _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioFileComponentSetUserDataProc)(void * _Nonnull, UInt32, UInt32, UInt32, const void * _Nonnull);
typedef OSStatus (*AudioFileComponentRemoveUserDataProc)(void * _Nonnull, UInt32, UInt32);
typedef OSStatus (*AudioFileComponentExtensionIsThisFormatProc)(void * _Nonnull, CFStringRef _Nonnull, UInt32 * _Nonnull);
typedef OSStatus (*AudioFileComponentFileDataIsThisFormatProc)(void * _Nonnull, UInt32, const void * _Nonnull, UInt32 * _Nonnull);
typedef OSStatus (*AudioFileComponentGetGlobalInfoSizeProc)(void * _Nonnull, AudioFileComponentPropertyID, UInt32, const void * _Nullable, UInt32 * _Nonnull);
typedef OSStatus (*AudioFileComponentGetGlobalInfoProc)(void * _Nonnull, AudioFileComponentPropertyID, UInt32, const void * _Nullable, UInt32 * _Nonnull, void * _Nonnull);

#ifdef __cplusplus
}
#endif
