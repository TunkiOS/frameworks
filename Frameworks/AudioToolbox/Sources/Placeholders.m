// Placeholder bodies for what AudioToolbox declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AudioToolbox/AudioToolbox.h>
#import <AudioToolbox/AUAudioUnit.h>
#import <AudioToolbox/AUAudioUnitImplementation.h>
#import <AudioToolbox/AUCocoaUIView.h>
#import <AudioToolbox/AUComponent.h>
#import <AudioToolbox/AUGraph.h>
#import <AudioToolbox/AUHeadTrackingBinauralRenderer.h>
#import <AudioToolbox/AUMIDIController.h>
#import <AudioToolbox/AUParameters.h>
#import <AudioToolbox/AudioCodec.h>
#import <AudioToolbox/AudioComponent.h>
#import <AudioToolbox/AudioConverter.h>
#import <AudioToolbox/AudioFile.h>
#import <AudioToolbox/AudioFileComponent.h>
#import <AudioToolbox/AudioFileStream.h>
#import <AudioToolbox/AudioFormat.h>
#import <AudioToolbox/AudioHardwareService.h>
#import <AudioToolbox/AudioOutputUnit.h>
#import <AudioToolbox/AudioQueue.h>
#import <AudioToolbox/AudioServices.h>
#import <AudioToolbox/AudioSession.h>
#import <AudioToolbox/AudioUnit.h>
#import <AudioToolbox/AudioUnitCarbonView.h>
#import <AudioToolbox/AudioUnitParameters.h>
#import <AudioToolbox/AudioUnitProperties.h>
#import <AudioToolbox/AudioUnitUtilities.h>
#import <AudioToolbox/AudioWorkInterval.h>
#import <AudioToolbox/CAFFile.h>
#import <AudioToolbox/CAShow.h>
#import <AudioToolbox/CoreAudioClock.h>
#import <AudioToolbox/DefaultAudioOutput.h>
#import <AudioToolbox/ExtendedAudioFile.h>
#import <AudioToolbox/MusicDevice.h>
#import <AudioToolbox/MusicPlayer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"CoreAudio\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreMIDI\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AudioToolbox: %s is not implemented\n", name);
    abort();
}

OSStatus AUEventListenerAddEventType(AUEventListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitEvent * _Nonnull inEvent) { Stop(__func__); }
OSStatus AUEventListenerCreate(AUEventListenerProc _Nonnull inProc, void * _Nullable inUserData, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, Float32 inNotificationInterval, Float32 inValueChangeGranularity, AUEventListenerRef _Nullable * _Nonnull outListener) { Stop(__func__); }
OSStatus AUEventListenerCreateWithDispatchQueue(AUEventListenerRef _Nullable * _Nonnull outListener, Float32 inNotificationInterval, Float32 inValueChangeGranularity, dispatch_queue_t _Nonnull inDispatchQueue, AUEventListenerBlock _Nonnull inBlock) { Stop(__func__); }
OSStatus AUEventListenerNotify(AUEventListenerRef _Nullable inSendingListener, void * _Nullable inSendingObject, const AudioUnitEvent * _Nonnull inEvent) { Stop(__func__); }
OSStatus AUEventListenerRemoveEventType(AUEventListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitEvent * _Nonnull inEvent) { Stop(__func__); }
OSStatus AUGraphAddNode(AUGraph _Nonnull inGraph, const AudioComponentDescription * _Nonnull inDescription, AUNode * _Nonnull outNode) { Stop(__func__); }
OSStatus AUGraphAddRenderNotify(AUGraph _Nonnull inGraph, AURenderCallback _Nonnull inCallback, void * _Nullable inRefCon) { Stop(__func__); }
OSStatus AUGraphClearConnections(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphClose(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphConnectNodeInput(AUGraph _Nonnull inGraph, AUNode inSourceNode, UInt32 inSourceOutputNumber, AUNode inDestNode, UInt32 inDestInputNumber) { Stop(__func__); }
OSStatus AUGraphCountNodeConnections(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull outNumConnections) { Stop(__func__); }
OSStatus AUGraphCountNodeInteractions(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull outNumInteractions) { Stop(__func__); }
OSStatus AUGraphDisconnectNodeInput(AUGraph _Nonnull inGraph, AUNode inDestNode, UInt32 inDestInputNumber) { Stop(__func__); }
OSStatus AUGraphGetCPULoad(AUGraph _Nonnull inGraph, Float32 * _Nonnull outAverageCPULoad) { Stop(__func__); }
OSStatus AUGraphGetConnectionInfo(AUGraph _Nonnull inGraph, UInt32 inConnectionIndex, AUNode * _Nonnull outSourceNode, UInt32 * _Nonnull outSourceOutputNumber, AUNode * _Nonnull outDestNode, UInt32 * _Nonnull outDestInputNumber) { Stop(__func__); }
OSStatus AUGraphGetIndNode(AUGraph _Nonnull inGraph, UInt32 inIndex, AUNode * _Nonnull outNode) { Stop(__func__); }
OSStatus AUGraphGetInteractionInfo(AUGraph _Nonnull inGraph, UInt32 inInteractionIndex, AUNodeInteraction * _Nonnull outInteraction) { Stop(__func__); }
OSStatus AUGraphGetMaxCPULoad(AUGraph _Nonnull inGraph, Float32 * _Nonnull outMaxLoad) { Stop(__func__); }
OSStatus AUGraphGetNodeConnections(AUGraph _Nonnull inGraph, AUNode inNode, AudioUnitNodeConnection * _Nonnull outConnections, UInt32 * _Nonnull ioNumConnections) { Stop(__func__); }
OSStatus AUGraphGetNodeCount(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumberOfNodes) { Stop(__func__); }
OSStatus AUGraphGetNodeInfo(AUGraph _Nonnull inGraph, AUNode inNode, struct ComponentDescription * _Nonnull outDescription, UInt32 * _Nonnull outClassDataSize, void * _Nullable * _Nullable outClassData, AudioUnit _Nullable * _Nullable outAudioUnit) { Stop(__func__); }
OSStatus AUGraphGetNodeInfoSubGraph(const AUGraph _Nonnull inGraph, AUNode inNode, AUGraph _Nullable * _Nonnull outSubGraph) { Stop(__func__); }
OSStatus AUGraphGetNodeInteractions(AUGraph _Nonnull inGraph, AUNode inNode, UInt32 * _Nonnull ioNumInteractions, AUNodeInteraction * _Nonnull outInteractions) { Stop(__func__); }
OSStatus AUGraphGetNumberOfConnections(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumConnections) { Stop(__func__); }
OSStatus AUGraphGetNumberOfInteractions(AUGraph _Nonnull inGraph, UInt32 * _Nonnull outNumInteractions) { Stop(__func__); }
OSStatus AUGraphInitialize(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphIsInitialized(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsInitialized) { Stop(__func__); }
OSStatus AUGraphIsNodeSubGraph(const AUGraph _Nonnull inGraph, AUNode inNode, Boolean * _Nonnull outFlag) { Stop(__func__); }
OSStatus AUGraphIsOpen(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsOpen) { Stop(__func__); }
OSStatus AUGraphIsRunning(AUGraph _Nonnull inGraph, Boolean * _Nonnull outIsRunning) { Stop(__func__); }
OSStatus AUGraphNewNode(AUGraph _Nonnull inGraph, const struct ComponentDescription * _Nonnull inDescription, UInt32 inClassDataSize, const void * _Nonnull inClassData, AUNode * _Nonnull outNode) { Stop(__func__); }
OSStatus AUGraphNewNodeSubGraph(AUGraph _Nonnull inGraph, AUNode * _Nonnull outNode) { Stop(__func__); }
OSStatus AUGraphNodeInfo(AUGraph _Nonnull inGraph, AUNode inNode, AudioComponentDescription * _Nullable outDescription, AudioUnit _Nullable * _Nullable outAudioUnit) { Stop(__func__); }
OSStatus AUGraphOpen(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphRemoveNode(AUGraph _Nonnull inGraph, AUNode inNode) { Stop(__func__); }
OSStatus AUGraphRemoveRenderNotify(AUGraph _Nonnull inGraph, AURenderCallback _Nonnull inCallback, void * _Nullable inRefCon) { Stop(__func__); }
OSStatus AUGraphSetNodeInputCallback(AUGraph _Nonnull inGraph, AUNode inDestNode, UInt32 inDestInputNumber, const AURenderCallbackStruct * _Nonnull inInputCallback) { Stop(__func__); }
OSStatus AUGraphStart(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphStop(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphUninitialize(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus AUGraphUpdate(AUGraph _Nonnull inGraph, Boolean * _Nullable outIsUpdated) { Stop(__func__); }
OSStatus AUListenerAddParameter(AUParameterListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitParameter * _Nonnull inParameter) { Stop(__func__); }
OSStatus AUListenerCreate(AUParameterListenerProc _Nonnull inProc, void * _Nonnull inUserData, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, Float32 inNotificationInterval, AUParameterListenerRef _Nullable * _Nonnull outListener) { Stop(__func__); }
OSStatus AUListenerCreateWithDispatchQueue(AUParameterListenerRef _Nullable * _Nonnull outListener, Float32 inNotificationInterval, dispatch_queue_t _Nonnull inDispatchQueue, AUParameterListenerBlock _Nonnull inBlock) { Stop(__func__); }
OSStatus AUListenerDispose(AUParameterListenerRef _Nonnull inListener) { Stop(__func__); }
OSStatus AUListenerRemoveParameter(AUParameterListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitParameter * _Nonnull inParameter) { Stop(__func__); }
char * _Nonnull AUParameterFormatValue(Float64 inParameterValue, const AudioUnitParameter * _Nonnull inParameter, char * _Nonnull inTextBuffer, UInt32 inDigits) { Stop(__func__); }
OSStatus AUParameterListenerNotify(AUParameterListenerRef _Nullable inSendingListener, void * _Nullable inSendingObject, const AudioUnitParameter * _Nonnull inParameter) { Stop(__func__); }
OSStatus AUParameterSet(AUParameterListenerRef _Nullable inSendingListener, void * _Nullable inSendingObject, const AudioUnitParameter * _Nonnull inParameter, AudioUnitParameterValue inValue, UInt32 inBufferOffsetInFrames) { Stop(__func__); }
AudioUnitParameterValue AUParameterValueFromLinear(Float32 inLinearValue, const AudioUnitParameter * _Nonnull inParameter) { Stop(__func__); }
Float32 AUParameterValueToLinear(AudioUnitParameterValue inParameterValue, const AudioUnitParameter * _Nonnull inParameter) { Stop(__func__); }
OSStatus AudioCodecAppendInputBufferList(AudioCodec _Nonnull inCodec, const AudioBufferList * _Nonnull inBufferList, UInt32 * _Nonnull ioNumberPackets, const AudioStreamPacketDescription * _Nullable inPacketDescription, UInt32 * _Nonnull outBytesConsumed) { Stop(__func__); }
OSStatus AudioCodecAppendInputData(AudioCodec _Nonnull inCodec, const void * _Nonnull inInputData, UInt32 * _Nonnull ioInputDataByteSize, UInt32 * _Nonnull ioNumberPackets, const AudioStreamPacketDescription * _Nullable inPacketDescription) { Stop(__func__); }
OSStatus AudioCodecGetProperty(AudioCodec _Nonnull inCodec, AudioCodecPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioCodecGetPropertyInfo(AudioCodec _Nonnull inCodec, AudioCodecPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioCodecInitialize(AudioCodec _Nonnull inCodec, const AudioStreamBasicDescription * _Nullable inInputFormat, const AudioStreamBasicDescription * _Nullable inOutputFormat, const void * _Nullable inMagicCookie, UInt32 inMagicCookieByteSize) { Stop(__func__); }
OSStatus AudioCodecProduceOutputBufferList(AudioCodec _Nonnull inCodec, AudioBufferList * _Nonnull ioBufferList, UInt32 * _Nonnull ioNumberPackets, AudioStreamPacketDescription * _Nullable outPacketDescription, UInt32 * _Nonnull outStatus) { Stop(__func__); }
OSStatus AudioCodecProduceOutputPackets(AudioCodec _Nonnull inCodec, void * _Nonnull outOutputData, UInt32 * _Nonnull ioOutputDataByteSize, UInt32 * _Nonnull ioNumberPackets, AudioStreamPacketDescription * _Nullable outPacketDescription, UInt32 * _Nonnull outStatus) { Stop(__func__); }
OSStatus AudioCodecReset(AudioCodec _Nonnull inCodec) { Stop(__func__); }
OSStatus AudioCodecSetProperty(AudioCodec _Nonnull inCodec, AudioCodecPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioCodecUninitialize(AudioCodec _Nonnull inCodec) { Stop(__func__); }
OSStatus AudioComponentCopyConfigurationInfo(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable * _Nonnull outConfigurationInfo) { Stop(__func__); }
NSImage * _Nullable AudioComponentCopyIcon(AudioComponent _Nonnull comp) { Stop(__func__); }
OSStatus AudioComponentCopyName(AudioComponent _Nonnull inComponent, CFStringRef _Nullable * _Nonnull outName) { Stop(__func__); }
UInt32 AudioComponentCount(const AudioComponentDescription * _Nonnull inDesc) { Stop(__func__); }
AudioComponent _Nullable AudioComponentFindNext(AudioComponent _Nullable inComponent, const AudioComponentDescription * _Nonnull inDesc) { Stop(__func__); }
OSStatus AudioComponentGetDescription(AudioComponent _Nonnull inComponent, AudioComponentDescription * _Nonnull outDesc) { Stop(__func__); }
NSImage * _Nullable AudioComponentGetIcon(AudioComponent _Nonnull comp) { Stop(__func__); }
OSStatus AudioComponentGetVersion(AudioComponent _Nonnull inComponent, UInt32 * _Nonnull outVersion) { Stop(__func__); }
Boolean AudioComponentInstanceCanDo(AudioComponentInstance _Nonnull inInstance, SInt16 inSelectorID) { Stop(__func__); }
OSStatus AudioComponentInstanceDispose(AudioComponentInstance _Nonnull inInstance) { Stop(__func__); }
AudioComponent _Nonnull AudioComponentInstanceGetComponent(AudioComponentInstance _Nonnull inInstance) { Stop(__func__); }
OSStatus AudioComponentInstanceNew(AudioComponent _Nonnull inComponent, AudioComponentInstance _Nullable * _Nonnull outInstance) { Stop(__func__); }
void AudioComponentInstantiate(AudioComponent _Nonnull inComponent, AudioComponentInstantiationOptions inOptions, void (^ _Nonnull inCompletionHandler)(AudioComponentInstance _Nullable, OSStatus)) { Stop(__func__); }
AudioComponent _Nonnull AudioComponentRegister(const AudioComponentDescription * _Nonnull inDesc, CFStringRef _Nonnull inName, UInt32 inVersion, AudioComponentFactoryFunction _Nonnull inFactory) { Stop(__func__); }
OSStatus AudioComponentValidate(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable inValidationParameters, AudioComponentValidationResult * _Nonnull outValidationResult) { Stop(__func__); }
OSStatus AudioComponentValidateWithResults(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable inValidationParameters, void (^ _Nonnull inCompletionHandler)(AudioComponentValidationResult, CFDictionaryRef _Nonnull)) { Stop(__func__); }
OSStatus AudioConverterConvertBuffer(AudioConverterRef _Nonnull inAudioConverter, UInt32 inInputDataSize, const void * _Nonnull inInputData, UInt32 * _Nonnull ioOutputDataSize, void * _Nonnull outOutputData) { Stop(__func__); }
OSStatus AudioConverterConvertComplexBuffer(AudioConverterRef _Nonnull inAudioConverter, UInt32 inNumberPCMFrames, const AudioBufferList * _Nonnull inInputData, AudioBufferList * _Nonnull outOutputData) { Stop(__func__); }
OSStatus AudioConverterDispose(AudioConverterRef _Nonnull inAudioConverter) { Stop(__func__); }
OSStatus AudioConverterFillBuffer(AudioConverterRef _Nonnull inAudioConverter, AudioConverterInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataSize, void * _Nonnull outOutputData) { Stop(__func__); }
OSStatus AudioConverterFillComplexBuffer(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescription) { Stop(__func__); }
OSStatus AudioConverterFillComplexBufferRealtimeSafe(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProcRealtimeSafe _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescription) { Stop(__func__); }
OSStatus AudioConverterFillComplexBufferWithPacketDependencies(AudioConverterRef _Nonnull inAudioConverter, AudioConverterComplexInputDataProc _Nonnull inInputDataProc, void * _Nullable inInputDataProcUserData, UInt32 * _Nonnull ioOutputDataPacketSize, AudioBufferList * _Nonnull outOutputData, AudioStreamPacketDescription * _Nullable outPacketDescriptions, AudioStreamPacketDependencyDescription * _Nonnull outPacketDependencies) { Stop(__func__); }
OSStatus AudioConverterGetProperty(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioConverterGetPropertyInfo(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioConverterNew(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, AudioConverterRef _Nullable * _Nonnull outAudioConverter) { Stop(__func__); }
OSStatus AudioConverterNewSpecific(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, UInt32 inNumberClassDescriptions, const AudioClassDescription * _Nonnull inClassDescriptions, AudioConverterRef _Nullable * _Nonnull outAudioConverter) { Stop(__func__); }
OSStatus AudioConverterNewWithOptions(const AudioStreamBasicDescription * _Nonnull inSourceFormat, const AudioStreamBasicDescription * _Nonnull inDestinationFormat, AudioConverterOptions inOptions, AudioConverterRef _Nullable * _Nonnull outAudioConverter) { Stop(__func__); }
void AudioConverterPrepare(UInt32 inFlags, void * _Nullable ioReserved, void (^ _Nullable inCompletionBlock)(OSStatus)) { Stop(__func__); }
OSStatus AudioConverterReset(AudioConverterRef _Nonnull inAudioConverter) { Stop(__func__); }
OSStatus AudioConverterSetProperty(AudioConverterRef _Nonnull inAudioConverter, AudioConverterPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioFileClose(AudioFileID _Nonnull inAudioFile) { Stop(__func__); }
OSStatus AudioFileComponentCloseFile(AudioFileComponent _Nonnull inComponent) { Stop(__func__); }
OSStatus AudioFileComponentCountUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 * _Nonnull outNumberItems) { Stop(__func__); }
OSStatus AudioFileComponentCreate(AudioFileComponent _Nonnull inComponent, const struct FSRef * _Nonnull inParentRef, CFStringRef _Nonnull inFileName, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags, struct FSRef * _Nonnull outNewFileRef) { Stop(__func__); }
OSStatus AudioFileComponentCreateURL(AudioFileComponent _Nonnull inComponent, CFURLRef _Nonnull inFileRef, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags) { Stop(__func__); }
OSStatus AudioFileComponentDataIsThisFormat(AudioFileComponent _Nonnull inComponent, void * _Nullable inClientData, AudioFile_ReadProc _Nullable inReadFunc, AudioFile_WriteProc _Nullable inWriteFunc, AudioFile_GetSizeProc _Nullable inGetSizeFunc, AudioFile_SetSizeProc _Nullable inSetSizeFunc, UInt32 * _Nonnull outResult) { Stop(__func__); }
OSStatus AudioFileComponentExtensionIsThisFormat(AudioFileComponent _Nonnull inComponent, CFStringRef _Nonnull inExtension, UInt32 * _Nonnull outResult) { Stop(__func__); }
OSStatus AudioFileComponentFileDataIsThisFormat(AudioFileComponent _Nonnull inComponent, UInt32 inDataByteSize, const void * _Nonnull inData, UInt32 * _Nonnull outResult) { Stop(__func__); }
OSStatus AudioFileComponentFileIsThisFormat(AudioFileComponent _Nonnull inComponent, SInt16 inFileRefNum, UInt32 * _Nonnull outResult) { Stop(__func__); }
OSStatus AudioFileComponentGetGlobalInfo(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioFileComponentGetGlobalInfoSize(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull outPropertySize) { Stop(__func__); }
OSStatus AudioFileComponentGetProperty(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioFileComponentGetPropertyInfo(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 * _Nullable outPropertySize, UInt32 * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioFileComponentGetUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) { Stop(__func__); }
OSStatus AudioFileComponentGetUserDataAtOffset(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, SInt64 inOffset, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) { Stop(__func__); }
OSStatus AudioFileComponentGetUserDataSize(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull outUserDataSize) { Stop(__func__); }
OSStatus AudioFileComponentGetUserDataSize64(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt64 * _Nonnull outUserDataSize) { Stop(__func__); }
OSStatus AudioFileComponentInitialize(AudioFileComponent _Nonnull inComponent, const struct FSRef * _Nonnull inFileRef, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags) { Stop(__func__); }
OSStatus AudioFileComponentInitializeWithCallbacks(AudioFileComponent _Nonnull inComponent, void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc, UInt32 inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags) { Stop(__func__); }
OSStatus AudioFileComponentOpenFile(AudioFileComponent _Nonnull inComponent, const struct FSRef * _Nonnull inFileRef, SInt8 inPermissions, SInt16 inRefNum) { Stop(__func__); }
OSStatus AudioFileComponentOpenURL(AudioFileComponent _Nonnull inComponent, CFURLRef _Nonnull inFileRef, SInt8 inPermissions, int inFileDescriptor) { Stop(__func__); }
OSStatus AudioFileComponentOpenWithCallbacks(AudioFileComponent _Nonnull inComponent, void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc) { Stop(__func__); }
OSStatus AudioFileComponentOptimize(AudioFileComponent _Nonnull inComponent) { Stop(__func__); }
OSStatus AudioFileComponentReadBytes(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, void * _Nonnull outBuffer) { Stop(__func__); }
OSStatus AudioFileComponentReadPacketData(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, UInt32 * _Nonnull ioNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nonnull outBuffer) { Stop(__func__); }
OSStatus AudioFileComponentReadPackets(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, UInt32 * _Nonnull outNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nonnull outBuffer) { Stop(__func__); }
OSStatus AudioFileComponentRemoveUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex) { Stop(__func__); }
OSStatus AudioFileComponentSetProperty(AudioFileComponent _Nonnull inComponent, AudioFileComponentPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioFileComponentSetUserData(AudioFileComponent _Nonnull inComponent, UInt32 inUserDataID, UInt32 inIndex, UInt32 inUserDataSize, const void * _Nonnull inUserData) { Stop(__func__); }
OSStatus AudioFileComponentWriteBytes(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, const void * _Nonnull inBuffer) { Stop(__func__); }
OSStatus AudioFileComponentWritePackets(AudioFileComponent _Nonnull inComponent, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) { Stop(__func__); }
OSStatus AudioFileCountUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 * _Nonnull outNumberItems) { Stop(__func__); }
OSStatus AudioFileCreate(const struct FSRef * _Nonnull inParentRef, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, struct FSRef * _Nonnull outNewFileRef, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileCreateWithURL(CFURLRef _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileGetGlobalInfo(AudioFilePropertyID inPropertyID, UInt32 inSpecifierSize, void * _Nullable inSpecifier, UInt32 * _Nonnull ioDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioFileGetGlobalInfoSize(AudioFilePropertyID inPropertyID, UInt32 inSpecifierSize, void * _Nullable inSpecifier, UInt32 * _Nonnull outDataSize) { Stop(__func__); }
OSStatus AudioFileGetProperty(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 * _Nonnull ioDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioFileGetPropertyInfo(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 * _Nullable outDataSize, UInt32 * _Nullable isWritable) { Stop(__func__); }
OSStatus AudioFileGetUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) { Stop(__func__); }
OSStatus AudioFileGetUserDataAtOffset(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, SInt64 inOffset, UInt32 * _Nonnull ioUserDataSize, void * _Nonnull outUserData) { Stop(__func__); }
OSStatus AudioFileGetUserDataSize(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 * _Nonnull outUserDataSize) { Stop(__func__); }
OSStatus AudioFileGetUserDataSize64(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt64 * _Nonnull outUserDataSize) { Stop(__func__); }
OSStatus AudioFileInitialize(const struct FSRef * _Nonnull inFileRef, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileInitializeWithCallbacks(void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nonnull inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nonnull inSetSizeFunc, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inFormat, AudioFileFlags inFlags, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileOpen(const struct FSRef * _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileOpenURL(CFURLRef _Nonnull inFileRef, AudioFilePermissions inPermissions, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileOpenWithCallbacks(void * _Nonnull inClientData, AudioFile_ReadProc _Nonnull inReadFunc, AudioFile_WriteProc _Nullable inWriteFunc, AudioFile_GetSizeProc _Nonnull inGetSizeFunc, AudioFile_SetSizeProc _Nullable inSetSizeFunc, AudioFileTypeID inFileTypeHint, AudioFileID _Nullable * _Nonnull outAudioFile) { Stop(__func__); }
OSStatus AudioFileOptimize(AudioFileID _Nonnull inAudioFile) { Stop(__func__); }
OSStatus AudioFileReadBytes(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, void * _Nonnull outBuffer) { Stop(__func__); }
OSStatus AudioFileReadPacketData(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 * _Nonnull ioNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nullable outBuffer) { Stop(__func__); }
OSStatus AudioFileReadPackets(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 * _Nonnull outNumBytes, AudioStreamPacketDescription * _Nullable outPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, void * _Nullable outBuffer) { Stop(__func__); }
OSStatus AudioFileRemoveUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex) { Stop(__func__); }
OSStatus AudioFileSetProperty(AudioFileID _Nonnull inAudioFile, AudioFilePropertyID inPropertyID, UInt32 inDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioFileSetUserData(AudioFileID _Nonnull inAudioFile, UInt32 inUserDataID, UInt32 inIndex, UInt32 inUserDataSize, const void * _Nonnull inUserData) { Stop(__func__); }
OSStatus AudioFileStreamClose(AudioFileStreamID _Nonnull inAudioFileStream) { Stop(__func__); }
OSStatus AudioFileStreamGetProperty(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioFileStreamGetPropertyInfo(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 * _Nullable outPropertyDataSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioFileStreamOpen(void * _Nullable inClientData, AudioFileStream_PropertyListenerProc _Nonnull inPropertyListenerProc, AudioFileStream_PacketsProc _Nonnull inPacketsProc, AudioFileTypeID inFileTypeHint, AudioFileStreamID _Nullable * _Nonnull outAudioFileStream) { Stop(__func__); }
OSStatus AudioFileStreamParseBytes(AudioFileStreamID _Nonnull inAudioFileStream, UInt32 inDataByteSize, const void * _Nullable inData, AudioFileStreamParseFlags inFlags) { Stop(__func__); }
OSStatus AudioFileStreamSeek(AudioFileStreamID _Nonnull inAudioFileStream, SInt64 inPacketOffset, SInt64 * _Nonnull outDataByteOffset, AudioFileStreamSeekFlags * _Nonnull ioFlags) { Stop(__func__); }
OSStatus AudioFileStreamSetProperty(AudioFileStreamID _Nonnull inAudioFileStream, AudioFileStreamPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioFileWriteBytes(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, SInt64 inStartingByte, UInt32 * _Nonnull ioNumBytes, const void * _Nonnull inBuffer) { Stop(__func__); }
OSStatus AudioFileWritePackets(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) { Stop(__func__); }
OSStatus AudioFileWritePacketsWithDependencies(AudioFileID _Nonnull inAudioFile, Boolean inUseCache, UInt32 inNumBytes, const AudioStreamPacketDescription * _Nullable inPacketDescriptions, const AudioStreamPacketDependencyDescription * _Nonnull inPacketDependencies, SInt64 inStartingPacket, UInt32 * _Nonnull ioNumPackets, const void * _Nonnull inBuffer) { Stop(__func__); }
OSStatus AudioFormatGetProperty(AudioFormatPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nullable ioPropertyDataSize, void * _Nullable outPropertyData) { Stop(__func__); }
OSStatus AudioFormatGetPropertyInfo(AudioFormatPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull outPropertyDataSize) { Stop(__func__); }
OSStatus AudioHardwareServiceAddPropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, AudioObjectPropertyListenerProc inListener, void *inClientData) { Stop(__func__); }
OSStatus AudioHardwareServiceGetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, UInt32 inQualifierDataSize, const void *inQualifierData, UInt32 *ioDataSize, void *outData) { Stop(__func__); }
OSStatus AudioHardwareServiceGetPropertyDataSize(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, UInt32 inQualifierDataSize, const void *inQualifierData, UInt32 *outDataSize) { Stop(__func__); }
Boolean AudioHardwareServiceHasProperty(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress) { Stop(__func__); }
OSStatus AudioHardwareServiceIsPropertySettable(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, Boolean *outIsSettable) { Stop(__func__); }
OSStatus AudioHardwareServiceRemovePropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, AudioObjectPropertyListenerProc inListener, void *inClientData) { Stop(__func__); }
OSStatus AudioHardwareServiceSetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress *inAddress, UInt32 inQualifierDataSize, const void *inQualifierData, UInt32 inDataSize, const void *inData) { Stop(__func__); }
OSStatus AudioOutputUnitStart(AudioUnit _Nonnull ci) { Stop(__func__); }
OSStatus AudioOutputUnitStop(AudioUnit _Nonnull ci) { Stop(__func__); }
OSStatus AudioQueueAddPropertyListener(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, AudioQueuePropertyListenerProc _Nonnull inProc, void * _Nullable inUserData) { Stop(__func__); }
OSStatus AudioQueueAllocateBuffer(AudioQueueRef _Nonnull inAQ, UInt32 inBufferByteSize, AudioQueueBufferRef _Nullable * _Nonnull outBuffer) { Stop(__func__); }
OSStatus AudioQueueAllocateBufferWithPacketDescriptions(AudioQueueRef _Nonnull inAQ, UInt32 inBufferByteSize, UInt32 inNumberPacketDescriptions, AudioQueueBufferRef _Nullable * _Nonnull outBuffer) { Stop(__func__); }
OSStatus AudioQueueCreateTimeline(AudioQueueRef _Nonnull inAQ, AudioQueueTimelineRef _Nullable * _Nonnull outTimeline) { Stop(__func__); }
OSStatus AudioQueueDeviceGetCurrentTime(AudioQueueRef _Nonnull inAQ, AudioTimeStamp * _Nonnull outTimeStamp) { Stop(__func__); }
OSStatus AudioQueueDeviceGetNearestStartTime(AudioQueueRef _Nonnull inAQ, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) { Stop(__func__); }
OSStatus AudioQueueDeviceTranslateTime(AudioQueueRef _Nonnull inAQ, const AudioTimeStamp * _Nonnull inTime, AudioTimeStamp * _Nonnull outTime) { Stop(__func__); }
OSStatus AudioQueueDispose(AudioQueueRef _Nonnull inAQ, Boolean inImmediate) { Stop(__func__); }
OSStatus AudioQueueDisposeTimeline(AudioQueueRef _Nonnull inAQ, AudioQueueTimelineRef _Nonnull inTimeline) { Stop(__func__); }
OSStatus AudioQueueEnqueueBuffer(AudioQueueRef _Nonnull inAQ, AudioQueueBufferRef _Nonnull inBuffer, UInt32 inNumPacketDescs, const AudioStreamPacketDescription * _Nullable inPacketDescs) { Stop(__func__); }
OSStatus AudioQueueEnqueueBufferWithParameters(AudioQueueRef _Nonnull inAQ, AudioQueueBufferRef _Nonnull inBuffer, UInt32 inNumPacketDescs, const AudioStreamPacketDescription * _Nullable inPacketDescs, UInt32 inTrimFramesAtStart, UInt32 inTrimFramesAtEnd, UInt32 inNumParamValues, const AudioQueueParameterEvent * _Nullable inParamValues, const AudioTimeStamp * _Nullable inStartTime, AudioTimeStamp * _Nullable outActualStartTime) { Stop(__func__); }
OSStatus AudioQueueFlush(AudioQueueRef _Nonnull inAQ) { Stop(__func__); }
OSStatus AudioQueueFreeBuffer(AudioQueueRef _Nonnull inAQ, AudioQueueBufferRef _Nonnull inBuffer) { Stop(__func__); }
OSStatus AudioQueueGetCurrentTime(AudioQueueRef _Nonnull inAQ, AudioQueueTimelineRef _Nullable inTimeline, AudioTimeStamp * _Nullable outTimeStamp, Boolean * _Nullable outTimelineDiscontinuity) { Stop(__func__); }
OSStatus AudioQueueGetParameter(AudioQueueRef _Nonnull inAQ, AudioQueueParameterID inParamID, AudioQueueParameterValue * _Nonnull outValue) { Stop(__func__); }
OSStatus AudioQueueGetProperty(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, void * _Nonnull outData, UInt32 * _Nonnull ioDataSize) { Stop(__func__); }
OSStatus AudioQueueGetPropertySize(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, UInt32 * _Nonnull outDataSize) { Stop(__func__); }
OSStatus AudioQueueNewInput(const AudioStreamBasicDescription * _Nonnull inFormat, AudioQueueInputCallback _Nonnull inCallbackProc, void * _Nullable inUserData, CFRunLoopRef _Nullable inCallbackRunLoop, CFStringRef _Nullable inCallbackRunLoopMode, UInt32 inFlags, AudioQueueRef _Nullable * _Nonnull outAQ) { Stop(__func__); }
OSStatus AudioQueueNewInputWithDispatchQueue(AudioQueueRef _Nullable * _Nonnull outAQ, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags, dispatch_queue_t _Nonnull inCallbackDispatchQueue, AudioQueueInputCallbackBlock _Nonnull inCallbackBlock) { Stop(__func__); }
OSStatus AudioQueueNewOutput(const AudioStreamBasicDescription * _Nonnull inFormat, AudioQueueOutputCallback _Nonnull inCallbackProc, void * _Nullable inUserData, CFRunLoopRef _Nullable inCallbackRunLoop, CFStringRef _Nullable inCallbackRunLoopMode, UInt32 inFlags, AudioQueueRef _Nullable * _Nonnull outAQ) { Stop(__func__); }
OSStatus AudioQueueNewOutputWithDispatchQueue(AudioQueueRef _Nullable * _Nonnull outAQ, const AudioStreamBasicDescription * _Nonnull inFormat, UInt32 inFlags, dispatch_queue_t _Nonnull inCallbackDispatchQueue, AudioQueueOutputCallbackBlock _Nonnull inCallbackBlock) { Stop(__func__); }
OSStatus AudioQueueOfflineRender(AudioQueueRef _Nonnull inAQ, const AudioTimeStamp * _Nonnull inTimestamp, AudioQueueBufferRef _Nonnull ioBuffer, UInt32 inNumberFrames) { Stop(__func__); }
OSStatus AudioQueuePause(AudioQueueRef _Nonnull inAQ) { Stop(__func__); }
OSStatus AudioQueuePrime(AudioQueueRef _Nonnull inAQ, UInt32 inNumberOfFramesToPrepare, UInt32 * _Nullable outNumberOfFramesPrepared) { Stop(__func__); }
OSStatus AudioQueueProcessingTapDispose(AudioQueueProcessingTapRef _Nonnull inAQTap) { Stop(__func__); }
OSStatus AudioQueueProcessingTapGetQueueTime(AudioQueueProcessingTapRef _Nonnull inAQTap, Float64 * _Nonnull outQueueSampleTime, UInt32 * _Nonnull outQueueFrameCount) { Stop(__func__); }
OSStatus AudioQueueProcessingTapGetSourceAudio(AudioQueueProcessingTapRef _Nonnull inAQTap, UInt32 inNumberFrames, AudioTimeStamp * _Nonnull ioTimeStamp, AudioQueueProcessingTapFlags * _Nonnull outFlags, UInt32 * _Nonnull outNumberFrames, AudioBufferList * _Nonnull ioData) { Stop(__func__); }
OSStatus AudioQueueProcessingTapNew(AudioQueueRef _Nonnull inAQ, AudioQueueProcessingTapCallback _Nonnull inCallback, void * _Nullable inClientData, AudioQueueProcessingTapFlags inFlags, UInt32 * _Nonnull outMaxFrames, AudioStreamBasicDescription * _Nonnull outProcessingFormat, AudioQueueProcessingTapRef _Nullable * _Nonnull outAQTap) { Stop(__func__); }
OSStatus AudioQueueRemovePropertyListener(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, AudioQueuePropertyListenerProc _Nonnull inProc, void * _Nullable inUserData) { Stop(__func__); }
OSStatus AudioQueueReset(AudioQueueRef _Nonnull inAQ) { Stop(__func__); }
OSStatus AudioQueueSetOfflineRenderFormat(AudioQueueRef _Nonnull inAQ, const AudioStreamBasicDescription * _Nullable inFormat, const AudioChannelLayout * _Nullable inLayout) { Stop(__func__); }
OSStatus AudioQueueSetParameter(AudioQueueRef _Nonnull inAQ, AudioQueueParameterID inParamID, AudioQueueParameterValue inValue) { Stop(__func__); }
OSStatus AudioQueueSetProperty(AudioQueueRef _Nonnull inAQ, AudioQueuePropertyID inID, const void * _Nonnull inData, UInt32 inDataSize) { Stop(__func__); }
OSStatus AudioQueueStart(AudioQueueRef _Nonnull inAQ, const AudioTimeStamp * _Nullable inStartTime) { Stop(__func__); }
OSStatus AudioQueueStop(AudioQueueRef _Nonnull inAQ, Boolean inImmediate) { Stop(__func__); }
OSStatus AudioServicesAddSystemSoundCompletion(SystemSoundID inSystemSoundID, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, AudioServicesSystemSoundCompletionProc _Nonnull inCompletionRoutine, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioServicesCreateSystemSoundID(CFURLRef _Nonnull inFileURL, SystemSoundID * _Nonnull outSystemSoundID) { Stop(__func__); }
OSStatus AudioServicesDisposeSystemSoundID(SystemSoundID inSystemSoundID) { Stop(__func__); }
OSStatus AudioServicesGetProperty(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nonnull ioPropertyDataSize, void * _Nullable outPropertyData) { Stop(__func__); }
OSStatus AudioServicesGetPropertyInfo(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 * _Nullable outPropertyDataSize, Boolean * _Nullable outWritable) { Stop(__func__); }
void AudioServicesPlayAlertSound(SystemSoundID inSystemSoundID) { Stop(__func__); }
void AudioServicesPlayAlertSoundWithCompletion(SystemSoundID inSystemSoundID, void (^ _Nullable inCompletionBlock)(void)) { Stop(__func__); }
void AudioServicesPlaySystemSound(SystemSoundID inSystemSoundID) { Stop(__func__); }
void AudioServicesPlaySystemSoundWithCompletion(SystemSoundID inSystemSoundID, void (^ _Nullable inCompletionBlock)(void)) { Stop(__func__); }
void AudioServicesRemoveSystemSoundCompletion(SystemSoundID inSystemSoundID) { Stop(__func__); }
OSStatus AudioServicesSetProperty(AudioServicesPropertyID inPropertyID, UInt32 inSpecifierSize, const void * _Nullable inSpecifier, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioUnitAddPropertyListener(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitPropertyListenerProc _Nonnull inProc, void * _Nullable inProcUserData) { Stop(__func__); }
OSStatus AudioUnitAddRenderNotify(AudioUnit _Nonnull inUnit, AURenderCallback _Nonnull inProc, void * _Nullable inProcUserData) { Stop(__func__); }
CFArrayRef _Nullable AudioUnitExtensionCopyComponentList(CFStringRef _Nonnull extensionIdentifier) { Stop(__func__); }
OSStatus AudioUnitExtensionSetComponentList(CFStringRef _Nonnull extensionIdentifier, CFArrayRef _Nullable audioComponentInfo) { Stop(__func__); }
OSStatus AudioUnitGetParameter(AudioUnit _Nonnull inUnit, AudioUnitParameterID inID, AudioUnitScope inScope, AudioUnitElement inElement, AudioUnitParameterValue * _Nonnull outValue) { Stop(__func__); }
OSStatus AudioUnitGetProperty(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement, void * _Nonnull outData, UInt32 * _Nonnull ioDataSize) { Stop(__func__); }
OSStatus AudioUnitGetPropertyInfo(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement, UInt32 * _Nullable outDataSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioUnitInitialize(AudioUnit _Nonnull inUnit) { Stop(__func__); }
OSStatus AudioUnitProcess(AudioUnit _Nonnull inUnit, AudioUnitRenderActionFlags * _Nullable ioActionFlags, const AudioTimeStamp * _Nonnull inTimeStamp, UInt32 inNumberFrames, AudioBufferList * _Nonnull ioData) { Stop(__func__); }
OSStatus AudioUnitProcessMultiple(AudioUnit _Nonnull inUnit, AudioUnitRenderActionFlags * _Nullable ioActionFlags, const AudioTimeStamp * _Nonnull inTimeStamp, UInt32 inNumberFrames, UInt32 inNumberInputBufferLists, const AudioBufferList * _Nonnull * _Nonnull inInputBufferLists, UInt32 inNumberOutputBufferLists, AudioBufferList * _Nonnull * _Nonnull ioOutputBufferLists) { Stop(__func__); }
OSStatus AudioUnitRemovePropertyListenerWithUserData(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitPropertyListenerProc _Nonnull inProc, void * _Nullable inProcUserData) { Stop(__func__); }
OSStatus AudioUnitRemoveRenderNotify(AudioUnit _Nonnull inUnit, AURenderCallback _Nonnull inProc, void * _Nullable inProcUserData) { Stop(__func__); }
OSStatus AudioUnitRender(AudioUnit _Nonnull inUnit, AudioUnitRenderActionFlags * _Nullable ioActionFlags, const AudioTimeStamp * _Nonnull inTimeStamp, UInt32 inOutputBusNumber, UInt32 inNumberFrames, AudioBufferList * _Nonnull ioData) { Stop(__func__); }
OSStatus AudioUnitReset(AudioUnit _Nonnull inUnit, AudioUnitScope inScope, AudioUnitElement inElement) { Stop(__func__); }
OSStatus AudioUnitScheduleParameters(AudioUnit _Nonnull inUnit, const AudioUnitParameterEvent * _Nonnull inParameterEvent, UInt32 inNumParamEvents) { Stop(__func__); }
OSStatus AudioUnitSetParameter(AudioUnit _Nonnull inUnit, AudioUnitParameterID inID, AudioUnitScope inScope, AudioUnitElement inElement, AudioUnitParameterValue inValue, UInt32 inBufferOffsetInFrames) { Stop(__func__); }
OSStatus AudioUnitSetProperty(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement, const void * _Nullable inData, UInt32 inDataSize) { Stop(__func__); }
OSStatus AudioUnitUninitialize(AudioUnit _Nonnull inUnit) { Stop(__func__); }
os_workgroup_interval_t _Nonnull AudioWorkIntervalCreate(const char * _Nonnull name, os_clockid_t clock, os_workgroup_attr_t _Nullable attr) { Stop(__func__); }
OSStatus CAClockAddListener(CAClockRef _Nonnull inCAClock, CAClockListenerProc _Nonnull inListenerProc, void * _Nonnull inUserData) { Stop(__func__); }
OSStatus CAClockArm(CAClockRef _Nonnull inCAClock) { Stop(__func__); }
OSStatus CAClockBarBeatTimeToBeats(CAClockRef _Nonnull inCAClock, const CABarBeatTime * _Nonnull inBarBeatTime, CAClockBeats * _Nonnull outBeats) { Stop(__func__); }
OSStatus CAClockBeatsToBarBeatTime(CAClockRef _Nonnull inCAClock, CAClockBeats inBeats, UInt16 inSubbeatDivisor, CABarBeatTime * _Nonnull outBarBeatTime) { Stop(__func__); }
OSStatus CAClockDisarm(CAClockRef _Nonnull inCAClock) { Stop(__func__); }
OSStatus CAClockDispose(CAClockRef _Nonnull inCAClock) { Stop(__func__); }
OSStatus CAClockGetCurrentTempo(CAClockRef _Nonnull inCAClock, CAClockTempo * _Nonnull outTempo, CAClockTime * _Nullable outTimestamp) { Stop(__func__); }
OSStatus CAClockGetCurrentTime(CAClockRef _Nonnull inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime * _Nonnull outTime) { Stop(__func__); }
OSStatus CAClockGetPlayRate(CAClockRef _Nonnull inCAClock, Float64 * _Nonnull outPlayRate) { Stop(__func__); }
OSStatus CAClockGetProperty(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus CAClockGetPropertyInfo(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus CAClockGetStartTime(CAClockRef _Nonnull inCAClock, CAClockTimeFormat inTimeFormat, CAClockTime * _Nonnull outTime) { Stop(__func__); }
OSStatus CAClockNew(UInt32 inReservedFlags, CAClockRef _Nullable * _Nonnull outCAClock) { Stop(__func__); }
OSStatus CAClockParseMIDI(CAClockRef _Nonnull inCAClock, const struct MIDIPacketList * _Nonnull inMIDIPacketList) { Stop(__func__); }
OSStatus CAClockRemoveListener(CAClockRef _Nonnull inCAClock, CAClockListenerProc _Nonnull inListenerProc, void * _Nonnull inUserData) { Stop(__func__); }
OSStatus CAClockSMPTETimeToSeconds(CAClockRef _Nonnull inCAClock, const SMPTETime * _Nonnull inSMPTETime, CAClockSeconds * _Nonnull outSeconds) { Stop(__func__); }
OSStatus CAClockSecondsToSMPTETime(CAClockRef _Nonnull inCAClock, CAClockSeconds inSeconds, UInt16 inSubframeDivisor, SMPTETime * _Nonnull outSMPTETime) { Stop(__func__); }
OSStatus CAClockSetCurrentTempo(CAClockRef _Nonnull inCAClock, CAClockTempo inTempo, const CAClockTime * _Nullable inTimestamp) { Stop(__func__); }
OSStatus CAClockSetCurrentTime(CAClockRef _Nonnull inCAClock, const CAClockTime * _Nonnull inTime) { Stop(__func__); }
OSStatus CAClockSetPlayRate(CAClockRef _Nonnull inCAClock, Float64 inPlayRate) { Stop(__func__); }
OSStatus CAClockSetProperty(CAClockRef _Nonnull inCAClock, CAClockPropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus CAClockStart(CAClockRef _Nonnull inCAClock) { Stop(__func__); }
OSStatus CAClockStop(CAClockRef _Nonnull inCAClock) { Stop(__func__); }
OSStatus CAClockTranslateTime(CAClockRef _Nonnull inCAClock, const CAClockTime * _Nonnull inTime, CAClockTimeFormat inOutputTimeFormat, CAClockTime * _Nonnull outTime) { Stop(__func__); }
void CAShow(void * _Nonnull inObject) { Stop(__func__); }
void CAShowFile(void * _Nonnull inObject, FILE * _Nonnull inFile) { Stop(__func__); }
OSStatus CopyInstrumentInfoFromSoundBank(CFURLRef _Nonnull inURL, CFArrayRef _Nullable * _Nonnull outInstrumentInfo) { Stop(__func__); }
OSStatus CopyNameFromSoundBank(CFURLRef _Nonnull inURL, CFStringRef _Nullable * _Nonnull outName) { Stop(__func__); }
OSStatus DisposeAUGraph(AUGraph _Nonnull inGraph) { Stop(__func__); }
OSStatus DisposeMusicEventIterator(MusicEventIterator _Nonnull inIterator) { Stop(__func__); }
OSStatus DisposeMusicPlayer(MusicPlayer _Nonnull inPlayer) { Stop(__func__); }
OSStatus DisposeMusicSequence(MusicSequence _Nonnull inSequence) { Stop(__func__); }
OSStatus ExtAudioFileCreateNew(const struct FSRef * _Nonnull inParentDir, CFStringRef _Nonnull inFileName, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileCreateWithURL(CFURLRef _Nonnull inURL, AudioFileTypeID inFileType, const AudioStreamBasicDescription * _Nonnull inStreamDesc, const AudioChannelLayout * _Nullable inChannelLayout, UInt32 inFlags, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileDispose(ExtAudioFileRef _Nonnull inExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileGetProperty(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus ExtAudioFileGetPropertyInfo(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus ExtAudioFileOpen(const struct FSRef * _Nonnull inFSRef, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileOpenURL(CFURLRef _Nonnull inURL, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileRead(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 * _Nonnull ioNumberFrames, AudioBufferList * _Nonnull ioData) { Stop(__func__); }
OSStatus ExtAudioFileSeek(ExtAudioFileRef _Nonnull inExtAudioFile, SInt64 inFrameOffset) { Stop(__func__); }
OSStatus ExtAudioFileSetProperty(ExtAudioFileRef _Nonnull inExtAudioFile, ExtAudioFilePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus ExtAudioFileTell(ExtAudioFileRef _Nonnull inExtAudioFile, SInt64 * _Nonnull outFrameOffset) { Stop(__func__); }
OSStatus ExtAudioFileWrapAudioFileID(AudioFileID _Nonnull inFileID, Boolean inForWriting, ExtAudioFileRef _Nullable * _Nonnull outExtAudioFile) { Stop(__func__); }
OSStatus ExtAudioFileWrite(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 inNumberFrames, const AudioBufferList * _Nonnull ioData) { Stop(__func__); }
OSStatus ExtAudioFileWriteAsync(ExtAudioFileRef _Nonnull inExtAudioFile, UInt32 inNumberFrames, const AudioBufferList * _Nullable ioData) { Stop(__func__); }
OSStatus GetNameFromSoundBank(const struct FSRef * _Nonnull inSoundBankRef, CFStringRef _Nullable * _Nonnull outName) { Stop(__func__); }
OSStatus MusicDeviceMIDIEvent(MusicDeviceComponent _Nonnull inUnit, UInt32 inStatus, UInt32 inData1, UInt32 inData2, UInt32 inOffsetSampleFrame) { Stop(__func__); }
OSStatus MusicDeviceMIDIEventList(MusicDeviceComponent _Nonnull inUnit, UInt32 inOffsetSampleFrame, const struct MIDIEventList * _Nonnull evtList) { Stop(__func__); }
OSStatus MusicDevicePrepareInstrument(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument) { Stop(__func__); }
OSStatus MusicDeviceReleaseInstrument(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument) { Stop(__func__); }
OSStatus MusicDeviceStartNote(MusicDeviceComponent _Nonnull inUnit, MusicDeviceInstrumentID inInstrument, MusicDeviceGroupID inGroupID, NoteInstanceID * _Nonnull outNoteInstanceID, UInt32 inOffsetSampleFrame, const MusicDeviceNoteParams * _Nonnull inParams) { Stop(__func__); }
OSStatus MusicDeviceStopNote(MusicDeviceComponent _Nonnull inUnit, MusicDeviceGroupID inGroupID, NoteInstanceID inNoteInstanceID, UInt32 inOffsetSampleFrame) { Stop(__func__); }
OSStatus MusicDeviceSysEx(MusicDeviceComponent _Nonnull inUnit, const UInt8 * _Nonnull inData, UInt32 inLength) { Stop(__func__); }
OSStatus MusicEventIteratorDeleteEvent(MusicEventIterator _Nonnull inIterator) { Stop(__func__); }
OSStatus MusicEventIteratorGetEventInfo(MusicEventIterator _Nonnull inIterator, MusicTimeStamp * _Nonnull outTimeStamp, MusicEventType * _Nonnull outEventType, const void * _Nullable * _Nonnull outEventData, UInt32 * _Nonnull outEventDataSize) { Stop(__func__); }
OSStatus MusicEventIteratorHasCurrentEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasCurEvent) { Stop(__func__); }
OSStatus MusicEventIteratorHasNextEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasNextEvent) { Stop(__func__); }
OSStatus MusicEventIteratorHasPreviousEvent(MusicEventIterator _Nonnull inIterator, Boolean * _Nonnull outHasPrevEvent) { Stop(__func__); }
OSStatus MusicEventIteratorNextEvent(MusicEventIterator _Nonnull inIterator) { Stop(__func__); }
OSStatus MusicEventIteratorPreviousEvent(MusicEventIterator _Nonnull inIterator) { Stop(__func__); }
OSStatus MusicEventIteratorSeek(MusicEventIterator _Nonnull inIterator, MusicTimeStamp inTimeStamp) { Stop(__func__); }
OSStatus MusicEventIteratorSetEventInfo(MusicEventIterator _Nonnull inIterator, MusicEventType inEventType, const void * _Nonnull inEventData) { Stop(__func__); }
OSStatus MusicEventIteratorSetEventTime(MusicEventIterator _Nonnull inIterator, MusicTimeStamp inTimeStamp) { Stop(__func__); }
OSStatus MusicPlayerGetBeatsForHostTime(MusicPlayer _Nonnull inPlayer, UInt64 inHostTime, MusicTimeStamp * _Nonnull outBeats) { Stop(__func__); }
OSStatus MusicPlayerGetHostTimeForBeats(MusicPlayer _Nonnull inPlayer, MusicTimeStamp inBeats, UInt64 * _Nonnull outHostTime) { Stop(__func__); }
OSStatus MusicPlayerGetPlayRateScalar(MusicPlayer _Nonnull inPlayer, Float64 * _Nonnull outScaleRate) { Stop(__func__); }
OSStatus MusicPlayerGetSequence(MusicPlayer _Nonnull inPlayer, MusicSequence _Nullable * _Nonnull outSequence) { Stop(__func__); }
OSStatus MusicPlayerGetTime(MusicPlayer _Nonnull inPlayer, MusicTimeStamp * _Nonnull outTime) { Stop(__func__); }
OSStatus MusicPlayerIsPlaying(MusicPlayer _Nonnull inPlayer, Boolean * _Nonnull outIsPlaying) { Stop(__func__); }
OSStatus MusicPlayerPreroll(MusicPlayer _Nonnull inPlayer) { Stop(__func__); }
OSStatus MusicPlayerSetPlayRateScalar(MusicPlayer _Nonnull inPlayer, Float64 inScaleRate) { Stop(__func__); }
OSStatus MusicPlayerSetSequence(MusicPlayer _Nonnull inPlayer, MusicSequence _Nullable inSequence) { Stop(__func__); }
OSStatus MusicPlayerSetTime(MusicPlayer _Nonnull inPlayer, MusicTimeStamp inTime) { Stop(__func__); }
OSStatus MusicPlayerStart(MusicPlayer _Nonnull inPlayer) { Stop(__func__); }
OSStatus MusicPlayerStop(MusicPlayer _Nonnull inPlayer) { Stop(__func__); }
OSStatus MusicSequenceBarBeatTimeToBeats(MusicSequence _Nonnull inSequence, const CABarBeatTime * _Nonnull inBarBeatTime, MusicTimeStamp * _Nonnull outBeats) { Stop(__func__); }
OSStatus MusicSequenceBeatsToBarBeatTime(MusicSequence _Nonnull inSequence, MusicTimeStamp inBeats, UInt32 inSubbeatDivisor, CABarBeatTime * _Nonnull outBarBeatTime) { Stop(__func__); }
OSStatus MusicSequenceDisposeTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nonnull inTrack) { Stop(__func__); }
OSStatus MusicSequenceFileCreate(MusicSequence _Nonnull inSequence, CFURLRef _Nonnull inFileRef, MusicSequenceFileTypeID inFileType, MusicSequenceFileFlags inFlags, SInt16 inResolution) { Stop(__func__); }
OSStatus MusicSequenceFileCreateData(MusicSequence _Nonnull inSequence, MusicSequenceFileTypeID inFileType, MusicSequenceFileFlags inFlags, SInt16 inResolution, CFDataRef _Nullable * _Nonnull outData) { Stop(__func__); }
OSStatus MusicSequenceFileLoad(MusicSequence _Nonnull inSequence, CFURLRef _Nonnull inFileRef, MusicSequenceFileTypeID inFileTypeHint, MusicSequenceLoadFlags inFlags) { Stop(__func__); }
OSStatus MusicSequenceFileLoadData(MusicSequence _Nonnull inSequence, CFDataRef _Nonnull inData, MusicSequenceFileTypeID inFileTypeHint, MusicSequenceLoadFlags inFlags) { Stop(__func__); }
OSStatus MusicSequenceGetAUGraph(MusicSequence _Nonnull inSequence, AUGraph _Nullable * _Nonnull outGraph) { Stop(__func__); }
OSStatus MusicSequenceGetBeatsForSeconds(MusicSequence _Nonnull inSequence, Float64 inSeconds, MusicTimeStamp * _Nonnull outBeats) { Stop(__func__); }
OSStatus MusicSequenceGetIndTrack(MusicSequence _Nonnull inSequence, UInt32 inTrackIndex, MusicTrack _Nullable * _Nonnull outTrack) { Stop(__func__); }
CFDictionaryRef _Nonnull MusicSequenceGetInfoDictionary(MusicSequence _Nonnull inSequence) { Stop(__func__); }
OSStatus MusicSequenceGetSecondsForBeats(MusicSequence _Nonnull inSequence, MusicTimeStamp inBeats, Float64 * _Nonnull outSeconds) { Stop(__func__); }
OSStatus MusicSequenceGetSequenceType(MusicSequence _Nonnull inSequence, MusicSequenceType * _Nonnull outType) { Stop(__func__); }
OSStatus MusicSequenceGetTempoTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nullable * _Nonnull outTrack) { Stop(__func__); }
OSStatus MusicSequenceGetTrackCount(MusicSequence _Nonnull inSequence, UInt32 * _Nonnull outNumberOfTracks) { Stop(__func__); }
OSStatus MusicSequenceGetTrackIndex(MusicSequence _Nonnull inSequence, MusicTrack _Nonnull inTrack, UInt32 * _Nonnull outTrackIndex) { Stop(__func__); }
OSStatus MusicSequenceLoadSMFDataWithFlags(MusicSequence _Nonnull inSequence, CFDataRef _Nonnull inData, MusicSequenceLoadFlags inFlags) { Stop(__func__); }
OSStatus MusicSequenceLoadSMFWithFlags(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inFileRef, MusicSequenceLoadFlags inFlags) { Stop(__func__); }
OSStatus MusicSequenceNewTrack(MusicSequence _Nonnull inSequence, MusicTrack _Nullable * _Nonnull outTrack) { Stop(__func__); }
OSStatus MusicSequenceReverse(MusicSequence _Nonnull inSequence) { Stop(__func__); }
OSStatus MusicSequenceSaveMIDIFile(MusicSequence _Nonnull inSequence, const struct FSRef * _Nonnull inParentDirectory, CFStringRef _Nonnull inFileName, UInt16 inResolution, UInt32 inFlags) { Stop(__func__); }
OSStatus MusicSequenceSaveSMFData(MusicSequence _Nonnull inSequence, CFDataRef _Nullable * _Nonnull outData, UInt16 inResolution) { Stop(__func__); }
OSStatus MusicSequenceSetAUGraph(MusicSequence _Nonnull inSequence, AUGraph _Nullable inGraph) { Stop(__func__); }
OSStatus MusicSequenceSetMIDIEndpoint(MusicSequence _Nonnull inSequence, MIDIEndpointRef inEndpoint) { Stop(__func__); }
OSStatus MusicSequenceSetSequenceType(MusicSequence _Nonnull inSequence, MusicSequenceType inType) { Stop(__func__); }
OSStatus MusicSequenceSetUserCallback(MusicSequence _Nonnull inSequence, MusicSequenceUserCallback _Nullable inCallback, void * _Nullable inClientData) { Stop(__func__); }
OSStatus MusicTrackClear(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime) { Stop(__func__); }
OSStatus MusicTrackCopyInsert(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nonnull inDestTrack, MusicTimeStamp inDestInsertTime) { Stop(__func__); }
OSStatus MusicTrackCut(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime) { Stop(__func__); }
OSStatus MusicTrackGetDestMIDIEndpoint(MusicTrack _Nonnull inTrack, MIDIEndpointRef * _Nonnull outEndpoint) { Stop(__func__); }
OSStatus MusicTrackGetDestNode(MusicTrack _Nonnull inTrack, AUNode * _Nonnull outNode) { Stop(__func__); }
OSStatus MusicTrackGetProperty(MusicTrack _Nonnull inTrack, UInt32 inPropertyID, void * _Nonnull outData, UInt32 * _Nonnull ioLength) { Stop(__func__); }
OSStatus MusicTrackGetSequence(MusicTrack _Nonnull inTrack, MusicSequence _Nullable * _Nonnull outSequence) { Stop(__func__); }
OSStatus MusicTrackMerge(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nonnull inDestTrack, MusicTimeStamp inDestInsertTime) { Stop(__func__); }
OSStatus MusicTrackMoveEvents(MusicTrack _Nonnull inTrack, MusicTimeStamp inStartTime, MusicTimeStamp inEndTime, MusicTimeStamp inMoveTime) { Stop(__func__); }
OSStatus MusicTrackNewAUPresetEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const AUPresetEvent * _Nonnull inPresetEvent) { Stop(__func__); }
OSStatus MusicTrackNewExtendedControlEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ExtendedControlEvent * _Nonnull inInfo) { Stop(__func__); }
OSStatus MusicTrackNewExtendedNoteEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ExtendedNoteOnEvent * _Nonnull inInfo) { Stop(__func__); }
OSStatus MusicTrackNewExtendedTempoEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, Float64 inBPM) { Stop(__func__); }
OSStatus MusicTrackNewMIDIChannelEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIChannelMessage * _Nonnull inMessage) { Stop(__func__); }
OSStatus MusicTrackNewMIDINoteEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDINoteMessage * _Nonnull inMessage) { Stop(__func__); }
OSStatus MusicTrackNewMIDIRawDataEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIRawData * _Nonnull inRawData) { Stop(__func__); }
OSStatus MusicTrackNewMetaEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MIDIMetaEvent * _Nonnull inMetaEvent) { Stop(__func__); }
OSStatus MusicTrackNewParameterEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const ParameterEvent * _Nonnull inInfo) { Stop(__func__); }
OSStatus MusicTrackNewUserEvent(MusicTrack _Nonnull inTrack, MusicTimeStamp inTimeStamp, const MusicEventUserData * _Nonnull inUserData) { Stop(__func__); }
OSStatus MusicTrackSetDestMIDIEndpoint(MusicTrack _Nonnull inTrack, MIDIEndpointRef inEndpoint) { Stop(__func__); }
OSStatus MusicTrackSetDestNode(MusicTrack _Nonnull inTrack, AUNode inNode) { Stop(__func__); }
OSStatus MusicTrackSetProperty(MusicTrack _Nonnull inTrack, UInt32 inPropertyID, void * _Nonnull inData, UInt32 inLength) { Stop(__func__); }
OSStatus NewAUGraph(AUGraph _Nullable * _Nonnull outGraph) { Stop(__func__); }
OSStatus NewMusicEventIterator(MusicTrack _Nonnull inTrack, MusicEventIterator _Nullable * _Nonnull outIterator) { Stop(__func__); }
OSStatus NewMusicPlayer(MusicPlayer _Nullable * _Nonnull outPlayer) { Stop(__func__); }
OSStatus NewMusicSequence(MusicSequence _Nullable * _Nonnull outSequence) { Stop(__func__); }
OSStatus NewMusicTrackFrom(MusicTrack _Nonnull inSourceTrack, MusicTimeStamp inSourceStartTime, MusicTimeStamp inSourceEndTime, MusicTrack _Nullable * _Nonnull outNewTrack) { Stop(__func__); }

@implementation AUAudioUnit
- (nullable instancetype)initWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable instancetype)initWithComponentDescription:(AudioComponentDescription)componentDescription error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
+ (void)instantiateWithComponentDescription:(AudioComponentDescription)componentDescription options:(AudioComponentInstantiationOptions)options completionHandler:(nonnull void (^)(AUAudioUnit * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (AudioComponentDescription)componentDescription { Stop(__func__); }
- (AudioComponent)component { Stop(__func__); }
- (NSString *)componentName { Stop(__func__); }
- (NSString *)audioUnitName { Stop(__func__); }
- (NSString *)manufacturerName { Stop(__func__); }
- (NSString *)audioUnitShortName { Stop(__func__); }
- (uint32_t)componentVersion { Stop(__func__); }
- (BOOL)allocateRenderResourcesAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)deallocateRenderResources { Stop(__func__); }
- (BOOL)renderResourcesAllocated { Stop(__func__); }
- (void)reset { Stop(__func__); }
- (AUAudioUnitBusArray *)inputBusses { Stop(__func__); }
- (AUAudioUnitBusArray *)outputBusses { Stop(__func__); }
- (AURenderBlock)renderBlock { Stop(__func__); }
- (AUScheduleParameterBlock)scheduleParameterBlock { Stop(__func__); }
- (NSInteger)tokenByAddingRenderObserver:(nonnull AURenderObserver)observer { Stop(__func__); }
- (void)removeRenderObserver:(NSInteger)token { Stop(__func__); }
- (AUAudioFrameCount)maximumFramesToRender { Stop(__func__); }
- (void)setMaximumFramesToRender:(AUAudioFrameCount)value { Stop(__func__); }
- (AUParameterTree *)parameterTree { Stop(__func__); }
- (void)setParameterTree:(AUParameterTree *)value { Stop(__func__); }
- (nonnull NSArray<NSNumber *> *)parametersForOverviewWithCount:(NSInteger)count { Stop(__func__); }
- (BOOL)allParameterValues { Stop(__func__); }
- (BOOL)isMusicDeviceOrEffect { Stop(__func__); }
- (NSInteger)virtualMIDICableCount { Stop(__func__); }
- (AUScheduleMIDIEventBlock)scheduleMIDIEventBlock { Stop(__func__); }
- (AUMIDIEventListBlock)scheduleMIDIEventListBlock { Stop(__func__); }
- (NSArray<NSString *> *)MIDIOutputNames { Stop(__func__); }
- (BOOL)providesUserInterface { Stop(__func__); }
- (AUMIDIOutputEventBlock)MIDIOutputEventBlock { Stop(__func__); }
- (void)setMIDIOutputEventBlock:(AUMIDIOutputEventBlock)value { Stop(__func__); }
- (AUMIDIEventListBlock)MIDIOutputEventListBlock { Stop(__func__); }
- (void)setMIDIOutputEventListBlock:(AUMIDIEventListBlock)value { Stop(__func__); }
- (MIDIProtocolID)AudioUnitMIDIProtocol { Stop(__func__); }
- (MIDIProtocolID)hostMIDIProtocol { Stop(__func__); }
- (void)setHostMIDIProtocol:(MIDIProtocolID)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)fullState { Stop(__func__); }
- (void)setFullState:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSDictionary<NSString *,id> *)fullStateForDocument { Stop(__func__); }
- (void)setFullStateForDocument:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (NSArray<AUAudioUnitPreset *> *)factoryPresets { Stop(__func__); }
- (NSArray<AUAudioUnitPreset *> *)userPresets { Stop(__func__); }
- (BOOL)saveUserPreset:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)deleteUserPreset:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nullable NSDictionary<NSString *,id> *)presetStateFor:(nonnull AUAudioUnitPreset *)userPreset error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)supportsUserPresets { Stop(__func__); }
- (BOOL)isLoadedInProcess { Stop(__func__); }
- (AUAudioUnitPreset *)currentPreset { Stop(__func__); }
- (void)setCurrentPreset:(AUAudioUnitPreset *)value { Stop(__func__); }
- (NSTimeInterval)latency { Stop(__func__); }
- (NSTimeInterval)tailTime { Stop(__func__); }
- (NSInteger)renderQuality { Stop(__func__); }
- (void)setRenderQuality:(NSInteger)value { Stop(__func__); }
- (BOOL)shouldBypassEffect { Stop(__func__); }
- (void)setShouldBypassEffect:(BOOL)value { Stop(__func__); }
- (BOOL)canProcessInPlace { Stop(__func__); }
- (BOOL)isRenderingOffline { Stop(__func__); }
- (void)setRenderingOffline:(BOOL)value { Stop(__func__); }
- (NSArray<NSNumber *> *)channelCapabilities { Stop(__func__); }
- (AUHostMusicalContextBlock)musicalContextBlock { Stop(__func__); }
- (void)setMusicalContextBlock:(AUHostMusicalContextBlock)value { Stop(__func__); }
- (AUHostTransportStateBlock)transportStateBlock { Stop(__func__); }
- (void)setTransportStateBlock:(AUHostTransportStateBlock)value { Stop(__func__); }
- (NSString *)contextName { Stop(__func__); }
- (void)setContextName:(NSString *)value { Stop(__func__); }
- (NSArray *)migrateFromPlugin { Stop(__func__); }
- (BOOL)supportsMPE { Stop(__func__); }
- (NSArray<NSNumber *> *)channelMap { Stop(__func__); }
- (void)setChannelMap:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (nonnull MIDICIProfileState *)profileStateForCable:(uint8_t)cable channel:(MIDIChannelNumber)channel { Stop(__func__); }
- (BOOL)enableProfile:(nonnull MIDICIProfile *)profile cable:(uint8_t)cable onChannel:(MIDIChannelNumber)channel error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)disableProfile:(nonnull MIDICIProfile *)profile cable:(uint8_t)cable onChannel:(MIDIChannelNumber)channel error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (AUMIDICIProfileChangedBlock)profileChangedBlock { Stop(__func__); }
- (void)setProfileChangedBlock:(AUMIDICIProfileChangedBlock)value { Stop(__func__); }
- (nonnull id<AUMessageChannel>)messageChannelFor:(nonnull NSString *)channelName { Stop(__func__); }
- (BOOL)canPerformInput { Stop(__func__); }
- (BOOL)canPerformOutput { Stop(__func__); }
- (BOOL)isInputEnabled { Stop(__func__); }
- (void)setInputEnabled:(BOOL)value { Stop(__func__); }
- (BOOL)isOutputEnabled { Stop(__func__); }
- (void)setOutputEnabled:(BOOL)value { Stop(__func__); }
- (AURenderPullInputBlock)outputProvider { Stop(__func__); }
- (void)setOutputProvider:(AURenderPullInputBlock)value { Stop(__func__); }
- (AUInputHandler)inputHandler { Stop(__func__); }
- (void)setInputHandler:(AUInputHandler)value { Stop(__func__); }
- (AUAudioObjectID)deviceID { Stop(__func__); }
- (BOOL)setDeviceID:(AUAudioObjectID)deviceID error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSTimeInterval)deviceInputLatency { Stop(__func__); }
- (NSTimeInterval)deviceOutputLatency { Stop(__func__); }
- (BOOL)isRunning { Stop(__func__); }
- (BOOL)startHardwareAndReturnError:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)stopHardware { Stop(__func__); }
- (os_workgroup_t)osWorkgroup { Stop(__func__); }
+ (void)registerSubclass:(nonnull Class)cls asComponentDescription:(AudioComponentDescription)componentDescription name:(nonnull NSString *)name version:(UInt32)version { Stop(__func__); }
- (AUInternalRenderBlock)internalRenderBlock { Stop(__func__); }
- (AURenderContextObserver)renderContextObserver { Stop(__func__); }
- (NSInteger)MIDIOutputBufferSizeHint { Stop(__func__); }
- (void)setMIDIOutputBufferSizeHint:(NSInteger)value { Stop(__func__); }
- (BOOL)shouldChangeToFormat:(nonnull AVAudioFormat *)format forBus:(nonnull AUAudioUnitBus *)bus { Stop(__func__); }
- (void)setRenderResourcesAllocated:(BOOL)flag { Stop(__func__); }
@end

@implementation AUAudioUnitBus
- (AVAudioFormat *)format { Stop(__func__); }
- (BOOL)setFormat:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (BOOL)shouldAllocateBuffer { Stop(__func__); }
- (void)setShouldAllocateBuffer:(BOOL)value { Stop(__func__); }
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSUInteger)index { Stop(__func__); }
- (AUAudioUnitBusType)busType { Stop(__func__); }
- (AUAudioUnit *)ownerAudioUnit { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedChannelLayoutTags { Stop(__func__); }
- (NSTimeInterval)contextPresentationLatency { Stop(__func__); }
- (void)setContextPresentationLatency:(NSTimeInterval)value { Stop(__func__); }
- (nullable instancetype)initWithFormat:(nonnull AVAudioFormat *)format error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedChannelCounts { Stop(__func__); }
- (void)setSupportedChannelCounts:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (AUAudioChannelCount)maximumChannelCount { Stop(__func__); }
- (void)setMaximumChannelCount:(AUAudioChannelCount)value { Stop(__func__); }
@end

@implementation AUAudioUnitBusArray
- (nonnull instancetype)initWithAudioUnit:(nonnull AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType busses:(nonnull NSArray<AUAudioUnitBus *> *)busArray { Stop(__func__); }
- (nonnull instancetype)initWithAudioUnit:(nonnull AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType { Stop(__func__); }
- (NSUInteger)count { Stop(__func__); }
- (nonnull AUAudioUnitBus *)objectAtIndexedSubscript:(NSUInteger)index { Stop(__func__); }
- (BOOL)isCountChangeable { Stop(__func__); }
- (BOOL)setBusCount:(NSUInteger)count error:(NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (void)addObserverToAllBusses:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath options:(NSKeyValueObservingOptions)options context:(void * _Nullable)context { Stop(__func__); }
- (void)removeObserverFromAllBusses:(nonnull NSObject *)observer forKeyPath:(nonnull NSString *)keyPath context:(void * _Nullable)context { Stop(__func__); }
- (AUAudioUnit *)ownerAudioUnit { Stop(__func__); }
- (AUAudioUnitBusType)busType { Stop(__func__); }
- (void)replaceBusses:(nonnull NSArray<AUAudioUnitBus *> *)busArray { Stop(__func__); }
- (NSUInteger)countByEnumeratingWithState:(nonnull NSFastEnumerationState *)state objects:(__unsafe_unretained id _Nullable * _Nonnull)buffer count:(NSUInteger)len { Stop(__func__); }
@end

@implementation AUAudioUnitPreset
- (NSInteger)number { Stop(__func__); }
- (void)setNumber:(NSInteger)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUAudioUnitV2Bridge
- (AudioUnit)audioUnit { Stop(__func__); }
@end

@implementation AUParameter
- (AUValue)minValue { Stop(__func__); }
- (AUValue)maxValue { Stop(__func__); }
- (AudioUnitParameterUnit)unit { Stop(__func__); }
- (NSString *)unitName { Stop(__func__); }
- (AudioUnitParameterOptions)flags { Stop(__func__); }
- (AUParameterAddress)address { Stop(__func__); }
- (NSArray<NSString *> *)valueStrings { Stop(__func__); }
- (NSArray<NSNumber *> *)dependentParameters { Stop(__func__); }
- (AUValue)value { Stop(__func__); }
- (void)setValue:(AUValue)value { Stop(__func__); }
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator { Stop(__func__); }
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator atHostTime:(uint64_t)hostTime { Stop(__func__); }
- (void)setValue:(AUValue)value originator:(AUParameterObserverToken _Nullable)originator atHostTime:(uint64_t)hostTime eventType:(AUParameterAutomationEventType)eventType { Stop(__func__); }
- (nonnull NSString *)stringFromValue:(const AUValue * _Nullable)value { Stop(__func__); }
- (AUValue)valueFromString:(nonnull NSString *)string { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUParameterGroup
- (NSArray<AUParameterNode *> *)children { Stop(__func__); }
- (NSArray<AUParameter *> *)allParameters { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUParameterNode
- (NSString *)identifier { Stop(__func__); }
- (NSString *)keyPath { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (nonnull NSString *)displayNameWithLength:(NSInteger)maximumLength { Stop(__func__); }
- (nonnull AUParameterObserverToken)tokenByAddingParameterObserver:(nonnull AUParameterObserver)observer { Stop(__func__); }
- (nonnull AUParameterObserverToken)tokenByAddingParameterRecordingObserver:(nonnull AUParameterRecordingObserver)observer { Stop(__func__); }
- (nonnull AUParameterObserverToken)tokenByAddingParameterAutomationObserver:(nonnull AUParameterAutomationObserver)observer { Stop(__func__); }
- (void)removeParameterObserver:(nonnull AUParameterObserverToken)token { Stop(__func__); }
- (AUImplementorValueObserver)implementorValueObserver { Stop(__func__); }
- (void)setImplementorValueObserver:(AUImplementorValueObserver)value { Stop(__func__); }
- (AUImplementorValueProvider)implementorValueProvider { Stop(__func__); }
- (void)setImplementorValueProvider:(AUImplementorValueProvider)value { Stop(__func__); }
- (AUImplementorStringFromValueCallback)implementorStringFromValueCallback { Stop(__func__); }
- (void)setImplementorStringFromValueCallback:(AUImplementorStringFromValueCallback)value { Stop(__func__); }
- (AUImplementorValueFromStringCallback)implementorValueFromStringCallback { Stop(__func__); }
- (void)setImplementorValueFromStringCallback:(AUImplementorValueFromStringCallback)value { Stop(__func__); }
- (AUImplementorDisplayNameWithLengthCallback)implementorDisplayNameWithLengthCallback { Stop(__func__); }
- (void)setImplementorDisplayNameWithLengthCallback:(AUImplementorDisplayNameWithLengthCallback)value { Stop(__func__); }
@end

@implementation AUParameterTree
- (AUParameter * _Nullable)parameterWithAddress:(AUParameterAddress)address { Stop(__func__); }
- (AUParameter * _Nullable)parameterWithID:(AudioUnitParameterID)paramID scope:(AudioUnitScope)scope element:(AudioUnitElement)element { Stop(__func__); }
+ (nonnull AUParameter *)createParameterWithIdentifier:(nonnull NSString *)identifier name:(nonnull NSString *)name address:(AUParameterAddress)address min:(AUValue)min max:(AUValue)max unit:(AudioUnitParameterUnit)unit unitName:(NSString * _Nullable)unitName flags:(AudioUnitParameterOptions)flags valueStrings:(NSArray<NSString *> * _Nullable)valueStrings dependentParameters:(NSArray<NSNumber *> * _Nullable)dependentParameters { Stop(__func__); }
+ (nonnull AUParameterGroup *)createGroupWithIdentifier:(nonnull NSString *)identifier name:(nonnull NSString *)name children:(nonnull NSArray<AUParameterNode *> *)children { Stop(__func__); }
+ (nonnull AUParameterGroup *)createGroupTemplate:(nonnull NSArray<AUParameterNode *> *)children { Stop(__func__); }
+ (nonnull AUParameterGroup *)createGroupFromTemplate:(nonnull AUParameterGroup *)templateGroup identifier:(nonnull NSString *)identifier name:(nonnull NSString *)name addressOffset:(AUParameterAddress)addressOffset { Stop(__func__); }
+ (nonnull AUParameterTree *)createTreeWithChildren:(nonnull NSArray<AUParameterNode *> *)children { Stop(__func__); }
@end
