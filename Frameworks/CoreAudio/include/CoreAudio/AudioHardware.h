#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <CoreAudio/AudioHardwareBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : int {
    kAudioObjectSystemObject = 1
};
#else

enum {
    kAudioObjectSystemObject = 1
};
#endif
typedef OSStatus (*AudioObjectPropertyListenerProc)(AudioObjectID, UInt32, const AudioObjectPropertyAddress * _Nonnull, void * _Nullable);
typedef void (^AudioObjectPropertyListenerBlock)(UInt32, const AudioObjectPropertyAddress * _Nonnull);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioObjectPropertyCreator = 'oplg',
    kAudioObjectPropertyListenerAdded = 'lisa',
    kAudioObjectPropertyListenerRemoved = 'lisr'
};
#else

enum {
    kAudioObjectPropertyCreator = 'oplg',
    kAudioObjectPropertyListenerAdded = 'lisa',
    kAudioObjectPropertyListenerRemoved = 'lisr'
};
#endif
extern void AudioObjectShow(AudioObjectID inObjectID) API_AVAILABLE(macos(10.4));
extern Boolean AudioObjectHasProperty(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectIsPropertySettable(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, Boolean * _Nonnull outIsSettable) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectGetPropertyDataSize(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 * _Nonnull outDataSize) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectGetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 * _Nonnull ioDataSize, void * _Nonnull outData) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectSetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 inDataSize, const void * _Nonnull inData) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectAddPropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, AudioObjectPropertyListenerProc _Nonnull inListener, void * _Nullable inClientData) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectRemovePropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, AudioObjectPropertyListenerProc _Nonnull inListener, void * _Nullable inClientData) API_AVAILABLE(macos(10.4));
extern OSStatus AudioObjectAddPropertyListenerBlock(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, dispatch_queue_t _Nullable inDispatchQueue, AudioObjectPropertyListenerBlock _Nonnull inListener) API_AVAILABLE(macos(10.7));
extern OSStatus AudioObjectRemovePropertyListenerBlock(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, dispatch_queue_t _Nullable inDispatchQueue, AudioObjectPropertyListenerBlock _Nonnull inListener) API_AVAILABLE(macos(10.7));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioSystemObjectClassID = 'asys'
};
#else

enum {
    kAudioSystemObjectClassID = 'asys'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioHardwarePowerHint : UInt32;
typedef enum AudioHardwarePowerHint AudioHardwarePowerHint;

enum AudioHardwarePowerHint : UInt32 {
    kAudioHardwarePowerHintNone = 0,
    kAudioHardwarePowerHintFavorSavingPower = 1
};
#else
typedef UInt32 AudioHardwarePowerHint;

enum {
    kAudioHardwarePowerHintNone = 0,
    kAudioHardwarePowerHintFavorSavingPower = 1
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioHardwarePropertyDevices = 'dev#',
    kAudioHardwarePropertyDefaultInputDevice = 'dIn ',
    kAudioHardwarePropertyDefaultOutputDevice = 'dOut',
    kAudioHardwarePropertyDefaultSystemOutputDevice = 'sOut',
    kAudioHardwarePropertyTranslateUIDToDevice = 'uidd',
    kAudioHardwarePropertyMixStereoToMono = 'stmo',
    kAudioHardwarePropertyPlugInList = 'plg#',
    kAudioHardwarePropertyTranslateBundleIDToPlugIn = 'bidp',
    kAudioHardwarePropertyTransportManagerList = 'tmg#',
    kAudioHardwarePropertyTranslateBundleIDToTransportManager = 'tmbi',
    kAudioHardwarePropertyBoxList = 'box#',
    kAudioHardwarePropertyTranslateUIDToBox = 'uidb',
    kAudioHardwarePropertyClockDeviceList = 'clk#',
    kAudioHardwarePropertyTranslateUIDToClockDevice = 'uidc',
    kAudioHardwarePropertyProcessIsMain = 'main',
    kAudioHardwarePropertyIsInitingOrExiting = 'inot',
    kAudioHardwarePropertyUserIDChanged = 'euid',
    kAudioHardwarePropertyProcessInputMute = 'pmin',
    kAudioHardwarePropertyProcessIsAudible = 'pmut',
    kAudioHardwarePropertySleepingIsAllowed = 'slep',
    kAudioHardwarePropertyUnloadingIsAllowed = 'unld',
    kAudioHardwarePropertyHogModeIsAllowed = 'hogr',
    kAudioHardwarePropertyUserSessionIsActiveOrHeadless = 'user',
    kAudioHardwarePropertyServiceRestarted = 'srst',
    kAudioHardwarePropertyPowerHint = 'powh',
    kAudioHardwarePropertyProcessObjectList = 'prs#',
    kAudioHardwarePropertyTranslatePIDToProcessObject = 'id2p',
    kAudioHardwarePropertyTapList = 'tps#',
    kAudioHardwarePropertyTranslateUIDToTap = 'uidt'
};
#else

enum {
    kAudioHardwarePropertyDevices = 'dev#',
    kAudioHardwarePropertyDefaultInputDevice = 'dIn ',
    kAudioHardwarePropertyDefaultOutputDevice = 'dOut',
    kAudioHardwarePropertyDefaultSystemOutputDevice = 'sOut',
    kAudioHardwarePropertyTranslateUIDToDevice = 'uidd',
    kAudioHardwarePropertyMixStereoToMono = 'stmo',
    kAudioHardwarePropertyPlugInList = 'plg#',
    kAudioHardwarePropertyTranslateBundleIDToPlugIn = 'bidp',
    kAudioHardwarePropertyTransportManagerList = 'tmg#',
    kAudioHardwarePropertyTranslateBundleIDToTransportManager = 'tmbi',
    kAudioHardwarePropertyBoxList = 'box#',
    kAudioHardwarePropertyTranslateUIDToBox = 'uidb',
    kAudioHardwarePropertyClockDeviceList = 'clk#',
    kAudioHardwarePropertyTranslateUIDToClockDevice = 'uidc',
    kAudioHardwarePropertyProcessIsMain = 'main',
    kAudioHardwarePropertyIsInitingOrExiting = 'inot',
    kAudioHardwarePropertyUserIDChanged = 'euid',
    kAudioHardwarePropertyProcessInputMute = 'pmin',
    kAudioHardwarePropertyProcessIsAudible = 'pmut',
    kAudioHardwarePropertySleepingIsAllowed = 'slep',
    kAudioHardwarePropertyUnloadingIsAllowed = 'unld',
    kAudioHardwarePropertyHogModeIsAllowed = 'hogr',
    kAudioHardwarePropertyUserSessionIsActiveOrHeadless = 'user',
    kAudioHardwarePropertyServiceRestarted = 'srst',
    kAudioHardwarePropertyPowerHint = 'powh',
    kAudioHardwarePropertyProcessObjectList = 'prs#',
    kAudioHardwarePropertyTranslatePIDToProcessObject = 'id2p',
    kAudioHardwarePropertyTapList = 'tps#',
    kAudioHardwarePropertyTranslateUIDToTap = 'uidt'
};
#endif
extern OSStatus AudioHardwareUnload(void) API_AVAILABLE(macos(10.1));
extern OSStatus AudioHardwareCreateAggregateDevice(CFDictionaryRef _Nonnull inDescription, AudioObjectID * _Nonnull outDeviceID) API_AVAILABLE(macos(10.9));
extern OSStatus AudioHardwareDestroyAggregateDevice(AudioObjectID inDeviceID) API_AVAILABLE(macos(10.9));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioPlugInCreateAggregateDevice = 'cagg',
    kAudioPlugInDestroyAggregateDevice = 'dagg'
};
#else

enum {
    kAudioPlugInCreateAggregateDevice = 'cagg',
    kAudioPlugInDestroyAggregateDevice = 'dagg'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioTransportManagerCreateEndPointDevice = 'cdev',
    kAudioTransportManagerDestroyEndPointDevice = 'ddev'
};
#else

enum {
    kAudioTransportManagerCreateEndPointDevice = 'cdev',
    kAudioTransportManagerDestroyEndPointDevice = 'ddev'
};
#endif
typedef OSStatus (*AudioDeviceIOProc)(AudioObjectID, const AudioTimeStamp * _Nonnull, const AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull, AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull, void * _Nullable) __attribute__((nonblocking));
typedef void (^AudioDeviceIOBlock)(const AudioTimeStamp * _Nonnull, const AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull, AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull) __attribute__((nonblocking));
typedef AudioDeviceIOProc AudioDeviceIOProcID;

struct AudioHardwareIOProcStreamUsage {
    void * _Nonnull mIOProc;
    UInt32 mNumberStreams;
    UInt32 mStreamIsOn[1];
};
typedef struct AudioHardwareIOProcStreamUsage AudioHardwareIOProcStreamUsage;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioDeviceStartTimeIsInputFlag = (1 << 0),
    kAudioDeviceStartTimeDontConsultDeviceFlag = (1 << 1),
    kAudioDeviceStartTimeDontConsultHALFlag = (1 << 2)
};
#else

enum {
    kAudioDeviceStartTimeIsInputFlag = (1 << 0),
    kAudioDeviceStartTimeDontConsultDeviceFlag = (1 << 1),
    kAudioDeviceStartTimeDontConsultHALFlag = (1 << 2)
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioDevicePropertyPlugIn = 'plug',
    kAudioDevicePropertyDeviceHasChanged = 'diff',
    kAudioDevicePropertyDeviceIsRunningSomewhere = 'gone',
    kAudioDeviceProcessorOverload = 'over',
    kAudioDevicePropertyIOStoppedAbnormally = 'stpd',
    kAudioDevicePropertyHogMode = 'oink',
    kAudioDevicePropertyBufferFrameSize = 'fsiz',
    kAudioDevicePropertyBufferFrameSizeRange = 'fsz#',
    kAudioDevicePropertyUsesVariableBufferFrameSizes = 'vfsz',
    kAudioDevicePropertyIOCycleUsage = 'ncyc',
    kAudioDevicePropertyStreamConfiguration = 'slay',
    kAudioDevicePropertyIOProcStreamUsage = 'suse',
    kAudioDevicePropertyActualSampleRate = 'asrt',
    kAudioDevicePropertyClockDevice = 'apcd',
    kAudioDevicePropertyIOThreadOSWorkgroup = 'oswg',
    kAudioDevicePropertyProcessMute = 'appm',
    kAudioDevicePropertyVoiceActivityDetectionEnable = 'vAd+',
    kAudioDevicePropertyVoiceActivityDetectionState = 'vAdS',
    kAudioDevicePropertySuggestedReferenceDevice API_AVAILABLE(macos(27.0)) = 'eord'
};
#else

enum {
    kAudioDevicePropertyPlugIn = 'plug',
    kAudioDevicePropertyDeviceHasChanged = 'diff',
    kAudioDevicePropertyDeviceIsRunningSomewhere = 'gone',
    kAudioDeviceProcessorOverload = 'over',
    kAudioDevicePropertyIOStoppedAbnormally = 'stpd',
    kAudioDevicePropertyHogMode = 'oink',
    kAudioDevicePropertyBufferFrameSize = 'fsiz',
    kAudioDevicePropertyBufferFrameSizeRange = 'fsz#',
    kAudioDevicePropertyUsesVariableBufferFrameSizes = 'vfsz',
    kAudioDevicePropertyIOCycleUsage = 'ncyc',
    kAudioDevicePropertyStreamConfiguration = 'slay',
    kAudioDevicePropertyIOProcStreamUsage = 'suse',
    kAudioDevicePropertyActualSampleRate = 'asrt',
    kAudioDevicePropertyClockDevice = 'apcd',
    kAudioDevicePropertyIOThreadOSWorkgroup = 'oswg',
    kAudioDevicePropertyProcessMute = 'appm',
    kAudioDevicePropertyVoiceActivityDetectionEnable = 'vAd+',
    kAudioDevicePropertyVoiceActivityDetectionState = 'vAdS',
    kAudioDevicePropertySuggestedReferenceDevice API_AVAILABLE(macos(27.0)) = 'eord'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioDevicePropertyJackIsConnected = 'jack',
    kAudioDevicePropertyVolumeScalar = 'volm',
    kAudioDevicePropertyVolumeDecibels = 'vold',
    kAudioDevicePropertyVolumeRangeDecibels = 'vdb#',
    kAudioDevicePropertyVolumeScalarToDecibels = 'v2db',
    kAudioDevicePropertyVolumeDecibelsToScalar = 'db2v',
    kAudioDevicePropertyStereoPan = 'span',
    kAudioDevicePropertyStereoPanChannels = 'spn#',
    kAudioDevicePropertyMute = 'mute',
    kAudioDevicePropertySolo = 'solo',
    kAudioDevicePropertyPhantomPower = 'phan',
    kAudioDevicePropertyPhaseInvert = 'phsi',
    kAudioDevicePropertyClipLight = 'clip',
    kAudioDevicePropertyTalkback = 'talb',
    kAudioDevicePropertyListenback = 'lsnb',
    kAudioDevicePropertyDataSource = 'ssrc',
    kAudioDevicePropertyDataSources = 'ssc#',
    kAudioDevicePropertyDataSourceNameForIDCFString = 'lscn',
    kAudioDevicePropertyDataSourceKindForID = 'ssck',
    kAudioDevicePropertyClockSource = 'csrc',
    kAudioDevicePropertyClockSources = 'csc#',
    kAudioDevicePropertyClockSourceNameForIDCFString = 'lcsn',
    kAudioDevicePropertyClockSourceKindForID = 'csck',
    kAudioDevicePropertyPlayThru = 'thru',
    kAudioDevicePropertyPlayThruSolo = 'thrs',
    kAudioDevicePropertyPlayThruVolumeScalar = 'mvsc',
    kAudioDevicePropertyPlayThruVolumeDecibels = 'mvdb',
    kAudioDevicePropertyPlayThruVolumeRangeDecibels = 'mvd#',
    kAudioDevicePropertyPlayThruVolumeScalarToDecibels = 'mv2d',
    kAudioDevicePropertyPlayThruVolumeDecibelsToScalar = 'mv2s',
    kAudioDevicePropertyPlayThruStereoPan = 'mspn',
    kAudioDevicePropertyPlayThruStereoPanChannels = 'msp#',
    kAudioDevicePropertyPlayThruDestination = 'mdds',
    kAudioDevicePropertyPlayThruDestinations = 'mdd#',
    kAudioDevicePropertyPlayThruDestinationNameForIDCFString = 'mddc',
    kAudioDevicePropertyChannelNominalLineLevel = 'nlvl',
    kAudioDevicePropertyChannelNominalLineLevels = 'nlv#',
    kAudioDevicePropertyChannelNominalLineLevelNameForIDCFString = 'lcnl',
    kAudioDevicePropertyHighPassFilterSetting = 'hipf',
    kAudioDevicePropertyHighPassFilterSettings = 'hip#',
    kAudioDevicePropertyHighPassFilterSettingNameForIDCFString = 'hipl',
    kAudioDevicePropertySubVolumeScalar = 'svlm',
    kAudioDevicePropertySubVolumeDecibels = 'svld',
    kAudioDevicePropertySubVolumeRangeDecibels = 'svd#',
    kAudioDevicePropertySubVolumeScalarToDecibels = 'sv2d',
    kAudioDevicePropertySubVolumeDecibelsToScalar = 'sd2v',
    kAudioDevicePropertySubMute = 'smut'
};
#else

enum {
    kAudioDevicePropertyJackIsConnected = 'jack',
    kAudioDevicePropertyVolumeScalar = 'volm',
    kAudioDevicePropertyVolumeDecibels = 'vold',
    kAudioDevicePropertyVolumeRangeDecibels = 'vdb#',
    kAudioDevicePropertyVolumeScalarToDecibels = 'v2db',
    kAudioDevicePropertyVolumeDecibelsToScalar = 'db2v',
    kAudioDevicePropertyStereoPan = 'span',
    kAudioDevicePropertyStereoPanChannels = 'spn#',
    kAudioDevicePropertyMute = 'mute',
    kAudioDevicePropertySolo = 'solo',
    kAudioDevicePropertyPhantomPower = 'phan',
    kAudioDevicePropertyPhaseInvert = 'phsi',
    kAudioDevicePropertyClipLight = 'clip',
    kAudioDevicePropertyTalkback = 'talb',
    kAudioDevicePropertyListenback = 'lsnb',
    kAudioDevicePropertyDataSource = 'ssrc',
    kAudioDevicePropertyDataSources = 'ssc#',
    kAudioDevicePropertyDataSourceNameForIDCFString = 'lscn',
    kAudioDevicePropertyDataSourceKindForID = 'ssck',
    kAudioDevicePropertyClockSource = 'csrc',
    kAudioDevicePropertyClockSources = 'csc#',
    kAudioDevicePropertyClockSourceNameForIDCFString = 'lcsn',
    kAudioDevicePropertyClockSourceKindForID = 'csck',
    kAudioDevicePropertyPlayThru = 'thru',
    kAudioDevicePropertyPlayThruSolo = 'thrs',
    kAudioDevicePropertyPlayThruVolumeScalar = 'mvsc',
    kAudioDevicePropertyPlayThruVolumeDecibels = 'mvdb',
    kAudioDevicePropertyPlayThruVolumeRangeDecibels = 'mvd#',
    kAudioDevicePropertyPlayThruVolumeScalarToDecibels = 'mv2d',
    kAudioDevicePropertyPlayThruVolumeDecibelsToScalar = 'mv2s',
    kAudioDevicePropertyPlayThruStereoPan = 'mspn',
    kAudioDevicePropertyPlayThruStereoPanChannels = 'msp#',
    kAudioDevicePropertyPlayThruDestination = 'mdds',
    kAudioDevicePropertyPlayThruDestinations = 'mdd#',
    kAudioDevicePropertyPlayThruDestinationNameForIDCFString = 'mddc',
    kAudioDevicePropertyChannelNominalLineLevel = 'nlvl',
    kAudioDevicePropertyChannelNominalLineLevels = 'nlv#',
    kAudioDevicePropertyChannelNominalLineLevelNameForIDCFString = 'lcnl',
    kAudioDevicePropertyHighPassFilterSetting = 'hipf',
    kAudioDevicePropertyHighPassFilterSettings = 'hip#',
    kAudioDevicePropertyHighPassFilterSettingNameForIDCFString = 'hipl',
    kAudioDevicePropertySubVolumeScalar = 'svlm',
    kAudioDevicePropertySubVolumeDecibels = 'svld',
    kAudioDevicePropertySubVolumeRangeDecibels = 'svd#',
    kAudioDevicePropertySubVolumeScalarToDecibels = 'sv2d',
    kAudioDevicePropertySubVolumeDecibelsToScalar = 'sd2v',
    kAudioDevicePropertySubMute = 'smut'
};
#endif
extern OSStatus AudioDeviceCreateIOProcID(AudioObjectID inDevice, AudioDeviceIOProc _Nonnull inProc, void * _Nullable inClientData, AudioDeviceIOProcID _Nullable * _Nonnull outIOProcID) API_AVAILABLE(macos(10.5));
extern OSStatus AudioDeviceCreateIOProcIDWithBlock(AudioDeviceIOProcID _Nullable * _Nonnull outIOProcID, AudioObjectID inDevice, dispatch_queue_t _Nullable inDispatchQueue, AudioDeviceIOBlock _Nonnull inIOBlock) API_AVAILABLE(macos(10.7));
extern OSStatus AudioDeviceDestroyIOProcID(AudioObjectID inDevice, AudioDeviceIOProcID _Nonnull inIOProcID) API_AVAILABLE(macos(10.5));
extern OSStatus AudioDeviceStart(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID) API_AVAILABLE(macos(10.0));
extern OSStatus AudioDeviceStartAtTime(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) API_AVAILABLE(macos(10.3));
extern OSStatus AudioDeviceStop(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID) API_AVAILABLE(macos(10.0));
extern OSStatus AudioDeviceGetCurrentTime(AudioObjectID inDevice, AudioTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.0));
extern OSStatus AudioDeviceTranslateTime(AudioObjectID inDevice, const AudioTimeStamp * _Nonnull inTime, AudioTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.0));
extern OSStatus AudioDeviceGetNearestStartTime(AudioObjectID inDevice, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) API_AVAILABLE(macos(10.3));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioAggregateDeviceClassID = 'aagg'
};
#else

enum {
    kAudioAggregateDeviceClassID = 'aagg'
};
#endif

#define kAudioAggregateDeviceUIDKey "uid"
#define kAudioAggregateDeviceNameKey "name"
#define kAudioAggregateDeviceSubDeviceListKey "subdevices"
#define kAudioAggregateDeviceMainSubDeviceKey "master"
#define kAudioAggregateDeviceClockDeviceKey "clock"
#define kAudioAggregateDeviceIsPrivateKey "private"
#define kAudioAggregateDeviceIsStackedKey "stacked"
#define kAudioAggregateDeviceTapListKey "taps"
#define kAudioAggregateDeviceTapAutoStartKey "tapautostart"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioAggregateDevicePropertyFullSubDeviceList = 'grup',
    kAudioAggregateDevicePropertyActiveSubDeviceList = 'agrp',
    kAudioAggregateDevicePropertyComposition = 'acom',
    kAudioAggregateDevicePropertyMainSubDevice = 'amst',
    kAudioAggregateDevicePropertyClockDevice = 'apcd',
    kAudioAggregateDevicePropertyTapList = 'tap#',
    kAudioAggregateDevicePropertySubTapList = 'atap'
};
#else

enum {
    kAudioAggregateDevicePropertyFullSubDeviceList = 'grup',
    kAudioAggregateDevicePropertyActiveSubDeviceList = 'agrp',
    kAudioAggregateDevicePropertyComposition = 'acom',
    kAudioAggregateDevicePropertyMainSubDevice = 'amst',
    kAudioAggregateDevicePropertyClockDevice = 'apcd',
    kAudioAggregateDevicePropertyTapList = 'tap#',
    kAudioAggregateDevicePropertySubTapList = 'atap'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioAggregateDriftCompensationMinQuality = 0,
    kAudioAggregateDriftCompensationLowQuality = 32,
    kAudioAggregateDriftCompensationMediumQuality = 64,
    kAudioAggregateDriftCompensationHighQuality = 96,
    kAudioAggregateDriftCompensationMaxQuality = 127
};
#else

enum {
    kAudioAggregateDriftCompensationMinQuality = 0,
    kAudioAggregateDriftCompensationLowQuality = 32,
    kAudioAggregateDriftCompensationMediumQuality = 64,
    kAudioAggregateDriftCompensationHighQuality = 96,
    kAudioAggregateDriftCompensationMaxQuality = 127
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioSubDeviceClassID = 'asub'
};
#else

enum {
    kAudioSubDeviceClassID = 'asub'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioSubDeviceDriftCompensationMinQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 0,
    kAudioSubDeviceDriftCompensationLowQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 32,
    kAudioSubDeviceDriftCompensationMediumQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 64,
    kAudioSubDeviceDriftCompensationHighQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 96,
    kAudioSubDeviceDriftCompensationMaxQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 127
};
#else

enum {
    kAudioSubDeviceDriftCompensationMinQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 0,
    kAudioSubDeviceDriftCompensationLowQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 32,
    kAudioSubDeviceDriftCompensationMediumQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 64,
    kAudioSubDeviceDriftCompensationHighQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 96,
    kAudioSubDeviceDriftCompensationMaxQuality API_DEPRECATED("No longer supported.", macos(13.0, 100000), ios(16.0, 100000)) = 127
};
#endif

#define kAudioSubDeviceUIDKey "uid"
#define kAudioSubDeviceNameKey "name"
#define kAudioSubDeviceInputChannelsKey "channels-in"
#define kAudioSubDeviceOutputChannelsKey "channels-out"
#define kAudioSubDeviceExtraInputLatencyKey "latency-in"
#define kAudioSubDeviceExtraOutputLatencyKey "latency-out"
#define kAudioSubDeviceDriftCompensationKey "drift"
#define kAudioSubDeviceDriftCompensationQualityKey "drift quality"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioSubDevicePropertyExtraLatency = 'xltc',
    kAudioSubDevicePropertyDriftCompensation = 'drft',
    kAudioSubDevicePropertyDriftCompensationQuality = 'drfq'
};
#else

enum {
    kAudioSubDevicePropertyExtraLatency = 'xltc',
    kAudioSubDevicePropertyDriftCompensation = 'drft',
    kAudioSubDevicePropertyDriftCompensationQuality = 'drfq'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioSubTapClassID = 'stap'
};
#else

enum {
    kAudioSubTapClassID = 'stap'
};
#endif

#define kAudioSubTapUIDKey "uid"
#define kAudioSubTapExtraInputLatencyKey "latency-in"
#define kAudioSubTapExtraOutputLatencyKey "latency-out"
#define kAudioSubTapDriftCompensationKey "drift"
#define kAudioSubTapDriftCompensationQualityKey "drift quality"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioSubTapPropertyExtraLatency = 'xltc',
    kAudioSubTapPropertyDriftCompensation = 'drft',
    kAudioSubTapPropertyDriftCompensationQuality = 'drfq'
};
#else

enum {
    kAudioSubTapPropertyExtraLatency = 'xltc',
    kAudioSubTapPropertyDriftCompensation = 'drft',
    kAudioSubTapPropertyDriftCompensationQuality = 'drfq'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioProcessClassID = 'clnt'
};
#else

enum {
    kAudioProcessClassID = 'clnt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioProcessPropertyPID = 'ppid',
    kAudioProcessPropertyBundleID = 'pbid',
    kAudioProcessPropertyDevices = 'pdv#',
    kAudioProcessPropertyIsRunning = 0x7069723f,
    kAudioProcessPropertyIsRunningInput = 'piri',
    kAudioProcessPropertyIsRunningOutput = 'piro'
};
#else

enum {
    kAudioProcessPropertyPID = 'ppid',
    kAudioProcessPropertyBundleID = 'pbid',
    kAudioProcessPropertyDevices = 'pdv#',
    kAudioProcessPropertyIsRunning = 0x7069723f,
    kAudioProcessPropertyIsRunningInput = 'piri',
    kAudioProcessPropertyIsRunningOutput = 'piro'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    kAudioTapClassID = 'tcls'
};
#else

enum {
    kAudioTapClassID = 'tcls'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioTapPropertyUID = 'tuid',
    kAudioTapPropertyDescription = 'tdsc',
    kAudioTapPropertyFormat = 'tfmt'
};
#else

enum {
    kAudioTapPropertyUID = 'tuid',
    kAudioTapPropertyDescription = 'tdsc',
    kAudioTapPropertyFormat = 'tfmt'
};
#endif

#ifdef __cplusplus
}
#endif

#include <CoreAudio/AudioHardwareDeprecated.h>
