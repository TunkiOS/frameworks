#include <AudioToolbox/AudioToolbox.h>
#include <TargetConditionals.h>

// Codecs, file components and instruments are only what a program registers, apart from the units that are always there. Their functions
// find the method that has the number of the call and hand it the instance's own storage and the same arguments.

extern AudioComponentMethod _Nullable AudioToolboxFindMethod(AudioComponentInstance _Nullable instance, SInt16 selector, void *_Nullable *_Nonnull context);

// The headers have no names for these.
typedef OSStatus (*AudioFileComponentFileIsThisFormatProc)(void *, SInt16, UInt32 *);
typedef OSStatus (*AudioFileComponentDataIsThisFormatProc)(void *, void *, AudioFile_ReadProc, AudioFile_WriteProc, AudioFile_GetSizeProc, AudioFile_SetSizeProc, UInt32 *);
#if TARGET_OS_OSX
typedef OSStatus (*AudioFileComponentCreateProc)(void *, const struct FSRef *, CFStringRef, const AudioStreamBasicDescription *, UInt32, struct FSRef *);
typedef OSStatus (*AudioFileComponentInitializeProc)(void *, const struct FSRef *, const AudioStreamBasicDescription *, UInt32);
typedef OSStatus (*AudioFileComponentOpenFileProc)(void *, const struct FSRef *, SInt8, SInt16);
#endif
typedef OSStatus (*MusicDeviceMIDIEventListProc)(void *, UInt32, const struct MIDIEventList *);
typedef OSStatus (*MusicDevicePrepareInstrumentProc)(void *, MusicDeviceInstrumentID);
typedef OSStatus (*MusicDeviceReleaseInstrumentProc)(void *, MusicDeviceInstrumentID);

#define CALL(instance, selector, type, ...) \
    void *context = NULL; \
    type method = (type)AudioToolboxFindMethod(instance, selector, &context); \
    if (!instance) return kAudio_ParamError; \
    return method ? method(context, ##__VA_ARGS__) : kAudio_UnimplementedError

OSStatus AudioCodecGetPropertyInfo(AudioCodec inCodec, AudioCodecPropertyID inPropertyID, UInt32 *outSize, Boolean *outWritable) {
    CALL(inCodec, kAudioCodecGetPropertyInfoSelect, AudioCodecGetPropertyInfoProc, inPropertyID, outSize, outWritable);
}
OSStatus AudioCodecGetProperty(AudioCodec inCodec, AudioCodecPropertyID inPropertyID, UInt32 *ioPropertyDataSize, void *outPropertyData) {
    CALL(inCodec, kAudioCodecGetPropertySelect, AudioCodecGetPropertyProc, inPropertyID, ioPropertyDataSize, outPropertyData);
}
OSStatus AudioCodecSetProperty(AudioCodec inCodec, AudioCodecPropertyID inPropertyID, UInt32 inPropertyDataSize, const void *inPropertyData) {
    CALL(inCodec, kAudioCodecSetPropertySelect, AudioCodecSetPropertyProc, inPropertyID, inPropertyDataSize, inPropertyData);
}
OSStatus AudioCodecInitialize(AudioCodec inCodec, const AudioStreamBasicDescription *inInputFormat, const AudioStreamBasicDescription *inOutputFormat, const void *inMagicCookie, UInt32 inMagicCookieByteSize) {
    CALL(inCodec, kAudioCodecInitializeSelect, AudioCodecInitializeProc, inInputFormat, inOutputFormat, inMagicCookie, inMagicCookieByteSize);
}
OSStatus AudioCodecUninitialize(AudioCodec inCodec) {
    CALL(inCodec, kAudioCodecUninitializeSelect, AudioCodecUninitializeProc);
}
OSStatus AudioCodecAppendInputData(AudioCodec inCodec, const void *inInputData, UInt32 *ioInputDataByteSize, UInt32 *ioNumberPackets, const AudioStreamPacketDescription *inPacketDescription) {
    CALL(inCodec, kAudioCodecAppendInputDataSelect, AudioCodecAppendInputDataProc, inInputData, ioInputDataByteSize, ioNumberPackets, inPacketDescription);
}
OSStatus AudioCodecProduceOutputPackets(AudioCodec inCodec, void *outOutputData, UInt32 *ioOutputDataByteSize, UInt32 *ioNumberPackets, AudioStreamPacketDescription *outPacketDescription, UInt32 *outStatus) {
    CALL(inCodec, kAudioCodecProduceOutputDataSelect, AudioCodecProduceOutputPacketsProc, outOutputData, ioOutputDataByteSize, ioNumberPackets, outPacketDescription, outStatus);
}
OSStatus AudioCodecAppendInputBufferList(AudioCodec inCodec, const AudioBufferList *inBufferList, UInt32 *ioNumberPackets, const AudioStreamPacketDescription *inPacketDescription, UInt32 *outBytesConsumed) {
    CALL(inCodec, kAudioCodecAppendInputBufferListSelect, AudioCodecAppendInputBufferListProc, inBufferList, ioNumberPackets, inPacketDescription, outBytesConsumed);
}
OSStatus AudioCodecProduceOutputBufferList(AudioCodec inCodec, AudioBufferList *ioBufferList, UInt32 *ioNumberPackets, AudioStreamPacketDescription *outPacketDescription, UInt32 *outStatus) {
    CALL(inCodec, kAudioCodecProduceOutputBufferListSelect, AudioCodecProduceOutputBufferListProc, ioBufferList, ioNumberPackets, outPacketDescription, outStatus);
}
OSStatus AudioCodecReset(AudioCodec inCodec) {
    CALL(inCodec, kAudioCodecResetSelect, AudioCodecResetProc);
}

OSStatus AudioFileComponentCreateURL(AudioFileComponent inComponent, CFURLRef inFileRef, const AudioStreamBasicDescription *inFormat, UInt32 inFlags) {
    CALL(inComponent, kAudioFileCreateURLSelect, AudioFileComponentCreateURLProc, inFileRef, inFormat, inFlags);
}
OSStatus AudioFileComponentOpenURL(AudioFileComponent inComponent, CFURLRef inFileRef, SInt8 inPermissions, int inFileDescriptor) {
    CALL(inComponent, kAudioFileOpenURLSelect, AudioFileComponentOpenURLProc, inFileRef, inPermissions, inFileDescriptor);
}
OSStatus AudioFileComponentOpenWithCallbacks(AudioFileComponent inComponent, void *inClientData, AudioFile_ReadProc inReadFunc, AudioFile_WriteProc inWriteFunc, AudioFile_GetSizeProc inGetSizeFunc, AudioFile_SetSizeProc inSetSizeFunc) {
    CALL(inComponent, kAudioFileOpenWithCallbacksSelect, AudioFileComponentOpenWithCallbacksProc, inClientData, inReadFunc, inWriteFunc, inGetSizeFunc, inSetSizeFunc);
}
OSStatus AudioFileComponentInitializeWithCallbacks(AudioFileComponent inComponent, void *inClientData, AudioFile_ReadProc inReadFunc, AudioFile_WriteProc inWriteFunc, AudioFile_GetSizeProc inGetSizeFunc, AudioFile_SetSizeProc inSetSizeFunc, UInt32 inFileType, const AudioStreamBasicDescription *inFormat, UInt32 inFlags) {
    CALL(inComponent, kAudioFileInitializeWithCallbacksSelect, AudioFileComponentInitializeWithCallbacksProc, inClientData, inReadFunc, inWriteFunc, inGetSizeFunc, inSetSizeFunc, inFileType, inFormat, inFlags);
}
OSStatus AudioFileComponentCloseFile(AudioFileComponent inComponent) {
    CALL(inComponent, kAudioFileCloseSelect, AudioFileComponentCloseProc);
}
OSStatus AudioFileComponentOptimize(AudioFileComponent inComponent) {
    CALL(inComponent, kAudioFileOptimizeSelect, AudioFileComponentOptimizeProc);
}
OSStatus AudioFileComponentReadBytes(AudioFileComponent inComponent, Boolean inUseCache, SInt64 inStartingByte, UInt32 *ioNumBytes, void *outBuffer) {
    CALL(inComponent, kAudioFileReadBytesSelect, AudioFileComponentReadBytesProc, inUseCache, inStartingByte, ioNumBytes, outBuffer);
}
OSStatus AudioFileComponentWriteBytes(AudioFileComponent inComponent, Boolean inUseCache, SInt64 inStartingByte, UInt32 *ioNumBytes, const void *inBuffer) {
    CALL(inComponent, kAudioFileWriteBytesSelect, AudioFileComponentWriteBytesProc, inUseCache, inStartingByte, ioNumBytes, inBuffer);
}
OSStatus AudioFileComponentReadPackets(AudioFileComponent inComponent, Boolean inUseCache, UInt32 *outNumBytes, AudioStreamPacketDescription *outPacketDescriptions, SInt64 inStartingPacket, UInt32 *ioNumPackets, void *outBuffer) {
    CALL(inComponent, kAudioFileReadPacketsSelect, AudioFileComponentReadPacketsProc, inUseCache, outNumBytes, outPacketDescriptions, inStartingPacket, ioNumPackets, outBuffer);
}
OSStatus AudioFileComponentReadPacketData(AudioFileComponent inComponent, Boolean inUseCache, UInt32 *ioNumBytes, AudioStreamPacketDescription *outPacketDescriptions, SInt64 inStartingPacket, UInt32 *ioNumPackets, void *outBuffer) {
    CALL(inComponent, kAudioFileReadPacketDataSelect, AudioFileComponentReadPacketDataProc, inUseCache, ioNumBytes, outPacketDescriptions, inStartingPacket, ioNumPackets, outBuffer);
}
OSStatus AudioFileComponentWritePackets(AudioFileComponent inComponent, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription *inPacketDescriptions, SInt64 inStartingPacket, UInt32 *ioNumPackets, const void *inBuffer) {
    CALL(inComponent, kAudioFileWritePacketsSelect, AudioFileComponentWritePacketsProc, inUseCache, inNumBytes, inPacketDescriptions, inStartingPacket, ioNumPackets, inBuffer);
}
OSStatus AudioFileComponentGetPropertyInfo(AudioFileComponent inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 *outPropertySize, UInt32 *outWritable) {
    CALL(inComponent, kAudioFileGetPropertyInfoSelect, AudioFileComponentGetPropertyInfoProc, inPropertyID, outPropertySize, outWritable);
}
OSStatus AudioFileComponentGetProperty(AudioFileComponent inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 *ioPropertyDataSize, void *outPropertyData) {
    CALL(inComponent, kAudioFileGetPropertySelect, AudioFileComponentGetPropertyProc, inPropertyID, ioPropertyDataSize, outPropertyData);
}
OSStatus AudioFileComponentSetProperty(AudioFileComponent inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inPropertyDataSize, const void *inPropertyData) {
    CALL(inComponent, kAudioFileSetPropertySelect, AudioFileComponentSetPropertyProc, inPropertyID, inPropertyDataSize, inPropertyData);
}
OSStatus AudioFileComponentCountUserData(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 *outNumberItems) {
    CALL(inComponent, kAudioFileCountUserDataSelect, AudioFileComponentCountUserDataProc, inUserDataID, outNumberItems);
}
OSStatus AudioFileComponentGetUserDataSize(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 *outUserDataSize) {
    CALL(inComponent, kAudioFileGetUserDataSizeSelect, AudioFileComponentGetUserDataSizeProc, inUserDataID, inIndex, outUserDataSize);
}
OSStatus AudioFileComponentGetUserDataSize64(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt64 *outUserDataSize) {
    CALL(inComponent, kAudioFileGetUserDataSize64Select, AudioFileComponentGetUserDataSize64Proc, inUserDataID, inIndex, outUserDataSize);
}
OSStatus AudioFileComponentGetUserData(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 *ioUserDataSize, void *outUserData) {
    CALL(inComponent, kAudioFileGetUserDataSelect, AudioFileComponentGetUserDataProc, inUserDataID, inIndex, ioUserDataSize, outUserData);
}
OSStatus AudioFileComponentGetUserDataAtOffset(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 inIndex, SInt64 inOffset, UInt32 *ioUserDataSize, void *outUserData) {
    CALL(inComponent, kAudioFileGetUserDataAtOffsetSelect, AudioFileComponentGetUserDataAtOffsetProc, inUserDataID, inIndex, inOffset, ioUserDataSize, outUserData);
}
OSStatus AudioFileComponentSetUserData(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 inUserDataSize, const void *inUserData) {
    CALL(inComponent, kAudioFileSetUserDataSelect, AudioFileComponentSetUserDataProc, inUserDataID, inIndex, inUserDataSize, inUserData);
}
OSStatus AudioFileComponentRemoveUserData(AudioFileComponent inComponent, UInt32 inUserDataID, UInt32 inIndex) {
    CALL(inComponent, kAudioFileRemoveUserDataSelect, AudioFileComponentRemoveUserDataProc, inUserDataID, inIndex);
}
OSStatus AudioFileComponentExtensionIsThisFormat(AudioFileComponent inComponent, CFStringRef inExtension, UInt32 *outResult) {
    CALL(inComponent, kAudioFileExtensionIsThisFormatSelect, AudioFileComponentExtensionIsThisFormatProc, inExtension, outResult);
}
OSStatus AudioFileComponentFileDataIsThisFormat(AudioFileComponent inComponent, UInt32 inDataByteSize, const void *inData, UInt32 *outResult) {
    CALL(inComponent, kAudioFileFileDataIsThisFormatSelect, AudioFileComponentFileDataIsThisFormatProc, inDataByteSize, inData, outResult);
}
OSStatus AudioFileComponentFileIsThisFormat(AudioFileComponent inComponent, SInt16 inFileRefNum, UInt32 *outResult) {
    CALL(inComponent, kAudioFileFileIsThisFormatSelect, AudioFileComponentFileIsThisFormatProc, inFileRefNum, outResult);
}
OSStatus AudioFileComponentDataIsThisFormat(AudioFileComponent inComponent, void *inClientData, AudioFile_ReadProc inReadFunc, AudioFile_WriteProc inWriteFunc, AudioFile_GetSizeProc inGetSizeFunc, AudioFile_SetSizeProc inSetSizeFunc, UInt32 *outResult) {
    CALL(inComponent, kAudioFileDataIsThisFormatSelect, AudioFileComponentDataIsThisFormatProc, inClientData, inReadFunc, inWriteFunc, inGetSizeFunc, inSetSizeFunc, outResult);
}
OSStatus AudioFileComponentGetGlobalInfoSize(AudioFileComponent inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inSpecifierSize, const void *inSpecifier, UInt32 *outPropertySize) {
    CALL(inComponent, kAudioFileGetGlobalInfoSizeSelect, AudioFileComponentGetGlobalInfoSizeProc, inPropertyID, inSpecifierSize, inSpecifier, outPropertySize);
}
OSStatus AudioFileComponentGetGlobalInfo(AudioFileComponent inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inSpecifierSize, const void *inSpecifier, UInt32 *ioPropertyDataSize, void *outPropertyData) {
    CALL(inComponent, kAudioFileGetGlobalInfoSelect, AudioFileComponentGetGlobalInfoProc, inPropertyID, inSpecifierSize, inSpecifier, ioPropertyDataSize, outPropertyData);
}
#if TARGET_OS_OSX
OSStatus AudioFileComponentCreate(AudioFileComponent inComponent, const struct FSRef *inParentRef, CFStringRef inFileName, const AudioStreamBasicDescription *inFormat, UInt32 inFlags, struct FSRef *outNewFileRef) {
    CALL(inComponent, kAudioFileCreateSelect, AudioFileComponentCreateProc, inParentRef, inFileName, inFormat, inFlags, outNewFileRef);
}
#endif
#if TARGET_OS_OSX
OSStatus AudioFileComponentInitialize(AudioFileComponent inComponent, const struct FSRef *inFileRef, const AudioStreamBasicDescription *inFormat, UInt32 inFlags) {
    CALL(inComponent, kAudioFileInitializeSelect, AudioFileComponentInitializeProc, inFileRef, inFormat, inFlags);
}
#endif
#if TARGET_OS_OSX
OSStatus AudioFileComponentOpenFile(AudioFileComponent inComponent, const struct FSRef *inFileRef, SInt8 inPermissions, SInt16 inRefNum) {
    CALL(inComponent, kAudioFileOpenSelect, AudioFileComponentOpenFileProc, inFileRef, inPermissions, inRefNum);
}
#endif

OSStatus MusicDeviceSysEx(MusicDeviceComponent inUnit, const UInt8 *inData, UInt32 inLength) {
    CALL(inUnit, kMusicDeviceSysExSelect, MusicDeviceSysExProc, inData, inLength);
}
OSStatus MusicDeviceMIDIEventList(MusicDeviceComponent inUnit, UInt32 inOffsetSampleFrame, const struct MIDIEventList *evtList) {
    CALL(inUnit, kMusicDeviceMIDIEventListSelect, MusicDeviceMIDIEventListProc, inOffsetSampleFrame, evtList);
}
OSStatus MusicDeviceStartNote(MusicDeviceComponent inUnit, MusicDeviceInstrumentID inInstrument, MusicDeviceGroupID inGroupID, NoteInstanceID *outNoteInstanceID, UInt32 inOffsetSampleFrame, const MusicDeviceNoteParams *inParams) {
    CALL(inUnit, kMusicDeviceStartNoteSelect, MusicDeviceStartNoteProc, inInstrument, inGroupID, outNoteInstanceID, inOffsetSampleFrame, inParams);
}
OSStatus MusicDeviceStopNote(MusicDeviceComponent inUnit, MusicDeviceGroupID inGroupID, NoteInstanceID inNoteInstanceID, UInt32 inOffsetSampleFrame) {
    CALL(inUnit, kMusicDeviceStopNoteSelect, MusicDeviceStopNoteProc, inGroupID, inNoteInstanceID, inOffsetSampleFrame);
}
OSStatus MusicDevicePrepareInstrument(MusicDeviceComponent inUnit, MusicDeviceInstrumentID inInstrument) {
    CALL(inUnit, kMusicDevicePrepareInstrumentSelect, MusicDevicePrepareInstrumentProc, inInstrument);
}
OSStatus MusicDeviceReleaseInstrument(MusicDeviceComponent inUnit, MusicDeviceInstrumentID inInstrument) {
    CALL(inUnit, kMusicDeviceReleaseInstrumentSelect, MusicDeviceReleaseInstrumentProc, inInstrument);
}
OSStatus AudioUnitProcess(AudioUnit inUnit, AudioUnitRenderActionFlags *ioActionFlags, const AudioTimeStamp *inTimeStamp, UInt32 inNumberFrames, AudioBufferList *ioData) {
    CALL(inUnit, kAudioUnitProcessSelect, AudioUnitProcessProc, ioActionFlags, inTimeStamp, inNumberFrames, ioData);
}
OSStatus AudioUnitProcessMultiple(AudioUnit inUnit, AudioUnitRenderActionFlags *ioActionFlags, const AudioTimeStamp *inTimeStamp, UInt32 inNumberFrames, UInt32 inNumberInputBufferLists, const AudioBufferList **inInputBufferLists, UInt32 inNumberOutputBufferLists, AudioBufferList **ioOutputBufferLists) {
    CALL(inUnit, kAudioUnitProcessMultipleSelect, AudioUnitProcessMultipleProc, ioActionFlags, inTimeStamp, inNumberFrames, inNumberInputBufferLists, inInputBufferLists, inNumberOutputBufferLists, ioOutputBufferLists);
}
