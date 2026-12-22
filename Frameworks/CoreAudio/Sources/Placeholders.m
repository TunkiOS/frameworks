// Placeholder bodies for what CoreAudio declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreAudio/CoreAudio.h>
#import <CoreAudio/AudioDriverPlugIn.h>
#import <CoreAudio/AudioHardware.h>
#import <CoreAudio/AudioHardwareBase.h>
#import <CoreAudio/AudioHardwareDeprecated.h>
#import <CoreAudio/AudioHardwareTapping.h>
#import <CoreAudio/AudioServerPlugIn.h>
#import <CoreAudio/CATapDescription.h>
#import <CoreAudio/CoreAudioTypes.h>
#import <CoreAudio/HostTime.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"IOKit\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreAudio: %s is not implemented\n", name);
    abort();
}

UInt64 AudioConvertHostTimeToNanos(UInt64 inHostTime) { Stop(__func__); }
UInt64 AudioConvertNanosToHostTime(UInt64 inNanos) { Stop(__func__); }
OSStatus AudioDeviceAddIOProc(AudioDeviceID inDevice, AudioDeviceIOProc _Nonnull inProc, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioDeviceAddPropertyListener(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, AudioDevicePropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioDeviceCreateIOProcID(AudioObjectID inDevice, AudioDeviceIOProc _Nonnull inProc, void * _Nullable inClientData, AudioDeviceIOProcID _Nullable * _Nonnull outIOProcID) { Stop(__func__); }
OSStatus AudioDeviceCreateIOProcIDWithBlock(AudioDeviceIOProcID _Nullable * _Nonnull outIOProcID, AudioObjectID inDevice, dispatch_queue_t _Nullable inDispatchQueue, AudioDeviceIOBlock _Nonnull inIOBlock) { Stop(__func__); }
OSStatus AudioDeviceDestroyIOProcID(AudioObjectID inDevice, AudioDeviceIOProcID _Nonnull inIOProcID) { Stop(__func__); }
OSStatus AudioDeviceGetCurrentTime(AudioObjectID inDevice, AudioTimeStamp * _Nonnull outTime) { Stop(__func__); }
OSStatus AudioDeviceGetNearestStartTime(AudioObjectID inDevice, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) { Stop(__func__); }
OSStatus AudioDeviceGetProperty(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioDeviceGetPropertyInfo(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioDeviceRead(AudioDeviceID inDevice, const AudioTimeStamp * _Nonnull inStartTime, AudioBufferList * _Nonnull outData) { Stop(__func__); }
OSStatus AudioDeviceRemoveIOProc(AudioDeviceID inDevice, AudioDeviceIOProc _Nonnull inProc) { Stop(__func__); }
OSStatus AudioDeviceRemovePropertyListener(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, AudioDevicePropertyListenerProc _Nonnull inProc) { Stop(__func__); }
OSStatus AudioDeviceSetProperty(AudioDeviceID inDevice, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioDeviceStart(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID) { Stop(__func__); }
OSStatus AudioDeviceStartAtTime(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) { Stop(__func__); }
OSStatus AudioDeviceStop(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID) { Stop(__func__); }
OSStatus AudioDeviceTranslateTime(AudioObjectID inDevice, const AudioTimeStamp * _Nonnull inTime, AudioTimeStamp * _Nonnull outTime) { Stop(__func__); }
OSStatus AudioDriverPlugInClose(AudioDeviceID inDevice) { Stop(__func__); }
OSStatus AudioDriverPlugInDeviceGetProperty(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioDriverPlugInDeviceGetPropertyInfo(AudioDeviceID inDevice, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioDriverPlugInDeviceSetProperty(AudioDeviceID inDevice, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, Boolean isInput, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioDriverPlugInOpen(AudioDriverPlugInHostInfo * _Nonnull inHostInfo) { Stop(__func__); }
OSStatus AudioDriverPlugInStreamGetProperty(AudioDeviceID inDevice, io_object_t inIOAudioStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioDriverPlugInStreamGetPropertyInfo(AudioDeviceID inDevice, io_object_t inIOAudioStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioDriverPlugInStreamSetProperty(AudioDeviceID inDevice, io_object_t inIOAudioStream, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
UInt64 AudioGetCurrentHostTime(void) { Stop(__func__); }
Float64 AudioGetHostClockFrequency(void) { Stop(__func__); }
UInt32 AudioGetHostClockMinimumTimeDelta(void) { Stop(__func__); }
OSStatus AudioHardwareAddPropertyListener(AudioHardwarePropertyID inPropertyID, AudioHardwarePropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioHardwareAddRunLoopSource(CFRunLoopSourceRef _Nonnull inRunLoopSource) { Stop(__func__); }
OSStatus AudioHardwareCreateAggregateDevice(CFDictionaryRef _Nonnull inDescription, AudioObjectID * _Nonnull outDeviceID) { Stop(__func__); }
OSStatus AudioHardwareCreateProcessTap(CATapDescription *inDescription, AudioObjectID *outTapID) { Stop(__func__); }
OSStatus AudioHardwareDestroyAggregateDevice(AudioObjectID inDeviceID) { Stop(__func__); }
OSStatus AudioHardwareDestroyProcessTap(AudioObjectID inTapID) { Stop(__func__); }
OSStatus AudioHardwareGetProperty(AudioHardwarePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioHardwareGetPropertyInfo(AudioHardwarePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioHardwareRemovePropertyListener(AudioHardwarePropertyID inPropertyID, AudioHardwarePropertyListenerProc _Nonnull inProc) { Stop(__func__); }
OSStatus AudioHardwareRemoveRunLoopSource(CFRunLoopSourceRef _Nonnull inRunLoopSource) { Stop(__func__); }
OSStatus AudioHardwareSetProperty(AudioHardwarePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }
OSStatus AudioHardwareUnload(void) { Stop(__func__); }
OSStatus AudioObjectAddPropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, AudioObjectPropertyListenerProc _Nonnull inListener, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioObjectAddPropertyListenerBlock(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, dispatch_queue_t _Nullable inDispatchQueue, AudioObjectPropertyListenerBlock _Nonnull inListener) { Stop(__func__); }
OSStatus AudioObjectGetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 * _Nonnull ioDataSize, void * _Nonnull outData) { Stop(__func__); }
OSStatus AudioObjectGetPropertyDataSize(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 * _Nonnull outDataSize) { Stop(__func__); }
Boolean AudioObjectHasProperty(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress) { Stop(__func__); }
OSStatus AudioObjectIsPropertySettable(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, Boolean * _Nonnull outIsSettable) { Stop(__func__); }
OSStatus AudioObjectRemovePropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, AudioObjectPropertyListenerProc _Nonnull inListener, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioObjectRemovePropertyListenerBlock(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, dispatch_queue_t _Nullable inDispatchQueue, AudioObjectPropertyListenerBlock _Nonnull inListener) { Stop(__func__); }
OSStatus AudioObjectSetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 inDataSize, const void * _Nonnull inData) { Stop(__func__); }
void AudioObjectShow(AudioObjectID inObjectID) { Stop(__func__); }
OSStatus AudioStreamAddPropertyListener(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, AudioStreamPropertyListenerProc _Nonnull inProc, void * _Nullable inClientData) { Stop(__func__); }
OSStatus AudioStreamGetProperty(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nonnull ioPropertyDataSize, void * _Nonnull outPropertyData) { Stop(__func__); }
OSStatus AudioStreamGetPropertyInfo(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 * _Nullable outSize, Boolean * _Nullable outWritable) { Stop(__func__); }
OSStatus AudioStreamRemovePropertyListener(AudioStreamID inStream, UInt32 inChannel, AudioDevicePropertyID inPropertyID, AudioStreamPropertyListenerProc _Nonnull inProc) { Stop(__func__); }
OSStatus AudioStreamSetProperty(AudioStreamID inStream, const AudioTimeStamp * _Nullable inWhen, UInt32 inChannel, AudioDevicePropertyID inPropertyID, UInt32 inPropertyDataSize, const void * _Nonnull inPropertyData) { Stop(__func__); }

@implementation CATapDescription
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initStereoMixdownOfProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap { Stop(__func__); }
- (nonnull instancetype)initStereoGlobalTapButExcludeProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap { Stop(__func__); }
- (nonnull instancetype)initMonoMixdownOfProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap { Stop(__func__); }
- (nonnull instancetype)initMonoGlobalTapButExcludeProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap { Stop(__func__); }
- (nonnull instancetype)initWithProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToIncludeInTap andDeviceUID:(nonnull NSString *)deviceUID withStream:(NSInteger)stream { Stop(__func__); }
- (nonnull instancetype)initExcludingProcesses:(nonnull NSArray<NSNumber *> *)processesObjectIDsToExcludeFromTap andDeviceUID:(nonnull NSString *)deviceUID withStream:(NSInteger)stream { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSUUID *)UUID { Stop(__func__); }
- (void)setUUID:(NSUUID *)value { Stop(__func__); }
- (NSArray<NSNumber *> *)processes { Stop(__func__); }
- (void)setProcesses:(NSArray<NSNumber *> *)value { Stop(__func__); }
- (NSArray<NSString *> *)bundleIDs { Stop(__func__); }
- (void)setBundleIDs:(NSArray<NSString *> *)value { Stop(__func__); }
- (BOOL)isMono { Stop(__func__); }
- (void)setMono:(BOOL)value { Stop(__func__); }
- (BOOL)isExclusive { Stop(__func__); }
- (void)setExclusive:(BOOL)value { Stop(__func__); }
- (BOOL)isMixdown { Stop(__func__); }
- (void)setMixdown:(BOOL)value { Stop(__func__); }
- (BOOL)isPrivate { Stop(__func__); }
- (void)setPrivate:(BOOL)value { Stop(__func__); }
- (BOOL)isProcessRestoreEnabled { Stop(__func__); }
- (void)setProcessRestoreEnabled:(BOOL)value { Stop(__func__); }
- (CATapMuteBehavior)isMuted { Stop(__func__); }
- (void)setMuteBehavior:(CATapMuteBehavior)value { Stop(__func__); }
- (NSString *)deviceUID { Stop(__func__); }
- (void)setDeviceUID:(NSString *)value { Stop(__func__); }
- (NSNumber *)stream { Stop(__func__); }
- (void)setStream:(NSNumber *)value { Stop(__func__); }
@end
