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
    /// The one object that is always there. It has the devices and the choice of default ones.
    kAudioObjectSystemObject = 1
};
#else

enum {
    /// The one object that is always there. It has the devices and the choice of default ones.
    kAudioObjectSystemObject = 1
};
#endif
/// Called after properties of an object changed, with their addresses.
typedef OSStatus (*AudioObjectPropertyListenerProc)(AudioObjectID, UInt32, const AudioObjectPropertyAddress * _Nonnull, void * _Nullable);
/// Called after properties of an object changed, with their addresses.
typedef void (^AudioObjectPropertyListenerBlock)(UInt32, const AudioObjectPropertyAddress * _Nonnull);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// The bundle identifier of what made the object, as a string to release.
    kAudioObjectPropertyCreator = 'oplg',
    kAudioObjectPropertyListenerAdded = 'lisa',
    kAudioObjectPropertyListenerRemoved = 'lisr'
};
#else

enum {
    /// The bundle identifier of what made the object, as a string to release.
    kAudioObjectPropertyCreator = 'oplg',
    kAudioObjectPropertyListenerAdded = 'lisa',
    kAudioObjectPropertyListenerRemoved = 'lisr'
};
#endif
/// Prints a line about an object, for debugging.
extern void AudioObjectShow(AudioObjectID inObjectID) API_AVAILABLE(macos(10.4));
/// Whether an object has a property.
extern Boolean AudioObjectHasProperty(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress) API_AVAILABLE(macos(10.4));
/// Finds out whether a property can be set.
extern OSStatus AudioObjectIsPropertySettable(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, Boolean * _Nonnull outIsSettable) API_AVAILABLE(macos(10.4));
/// How many bytes the value of a property has.
extern OSStatus AudioObjectGetPropertyDataSize(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 * _Nonnull outDataSize) API_AVAILABLE(macos(10.4));
/// Copies the value of a property. The size says how much room there is, and afterwards how much was used.
extern OSStatus AudioObjectGetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 * _Nonnull ioDataSize, void * _Nonnull outData) API_AVAILABLE(macos(10.4));
/// Sets a property.
extern OSStatus AudioObjectSetPropertyData(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, UInt32 inQualifierDataSize, const void * _Nullable inQualifierData, UInt32 inDataSize, const void * _Nonnull inData) API_AVAILABLE(macos(10.4));
/// Has a function called whenever a property changes.
extern OSStatus AudioObjectAddPropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, AudioObjectPropertyListenerProc _Nonnull inListener, void * _Nullable inClientData) API_AVAILABLE(macos(10.4));
/// Takes back a function that was added with the same context.
extern OSStatus AudioObjectRemovePropertyListener(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, AudioObjectPropertyListenerProc _Nonnull inListener, void * _Nullable inClientData) API_AVAILABLE(macos(10.4));
/// Has a block called whenever a property changes, on a queue if there is one.
extern OSStatus AudioObjectAddPropertyListenerBlock(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, dispatch_queue_t _Nullable inDispatchQueue, AudioObjectPropertyListenerBlock _Nonnull inListener) API_AVAILABLE(macos(10.7));
/// Takes back a block that was added with the same queue.
extern OSStatus AudioObjectRemovePropertyListenerBlock(AudioObjectID inObjectID, const AudioObjectPropertyAddress * _Nonnull inAddress, dispatch_queue_t _Nullable inDispatchQueue, AudioObjectPropertyListenerBlock _Nonnull inListener) API_AVAILABLE(macos(10.7));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioClassID {
    /// The class of the system object.
    kAudioSystemObjectClassID = 'asys'
};
#else

enum {
    /// The class of the system object.
    kAudioSystemObjectClassID = 'asys'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioHardwarePowerHint : UInt32;
/// How a program would trade power for performance.
typedef enum AudioHardwarePowerHint AudioHardwarePowerHint;

enum AudioHardwarePowerHint : UInt32 {
    /// No preference.
    kAudioHardwarePowerHintNone = 0,
    /// Rather save power, at the price of latency.
    kAudioHardwarePowerHintFavorSavingPower = 1
};
#else
typedef UInt32 AudioHardwarePowerHint;

enum {
    /// No preference.
    kAudioHardwarePowerHintNone = 0,
    /// Rather save power, at the price of latency.
    kAudioHardwarePowerHintFavorSavingPower = 1
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// The devices there are, as a list of objects.
    kAudioHardwarePropertyDevices = 'dev#',
    /// The device that programs record from if they don't choose one. Unknown if there is none.
    kAudioHardwarePropertyDefaultInputDevice = 'dIn ',
    /// The device that programs play on if they don't choose one.
    kAudioHardwarePropertyDefaultOutputDevice = 'dOut',
    /// The device for alerts and other sounds of the system.
    kAudioHardwarePropertyDefaultSystemOutputDevice = 'sOut',
    /// Finds a device by the UID in the qualifier, a string.
    kAudioHardwarePropertyTranslateUIDToDevice = 'uidd',
    /// Whether devices should mix their channels into one. Kept, and not acted on.
    kAudioHardwarePropertyMixStereoToMono = 'stmo',
    /// The plug-ins there are: none.
    kAudioHardwarePropertyPlugInList = 'plg#',
    /// Finds a plug-in by the bundle identifier in the qualifier.
    kAudioHardwarePropertyTranslateBundleIDToPlugIn = 'bidp',
    /// The managers of transports there are: none.
    kAudioHardwarePropertyTransportManagerList = 'tmg#',
    /// Finds a manager of a transport by the bundle identifier in the qualifier.
    kAudioHardwarePropertyTranslateBundleIDToTransportManager = 'tmbi',
    /// The boxes there are: none.
    kAudioHardwarePropertyBoxList = 'box#',
    /// Finds a box by the UID in the qualifier.
    kAudioHardwarePropertyTranslateUIDToBox = 'uidb',
    /// The clocks there are: none.
    kAudioHardwarePropertyClockDeviceList = 'clk#',
    /// Finds a clock by the UID in the qualifier.
    kAudioHardwarePropertyTranslateUIDToClockDevice = 'uidc',
    /// Whether this process is the first of those that share its audio.
    kAudioHardwarePropertyProcessIsMain = 'main',
    /// Whether the hardware is being set up or taken down.
    kAudioHardwarePropertyIsInitingOrExiting = 'inot',
    /// Set by a process after it changed its user.
    kAudioHardwarePropertyUserIDChanged = 'euid',
    /// Whether this process records silence. Kept, and not acted on.
    kAudioHardwarePropertyProcessInputMute = 'pmin',
    /// Whether this process is heard. Kept, and not acted on.
    kAudioHardwarePropertyProcessIsAudible = 'pmut',
    /// Whether the machine may sleep while this process uses a device. Kept, and not acted on.
    kAudioHardwarePropertySleepingIsAllowed = 'slep',
    /// Whether the hardware may be unloaded when no device runs. Kept, and not acted on.
    kAudioHardwarePropertyUnloadingIsAllowed = 'unld',
    /// Whether this process may take a device for itself unasked. Kept, and not acted on.
    kAudioHardwarePropertyHogModeIsAllowed = 'hogr',
    /// Whether the user of this process is the one at the machine.
    kAudioHardwarePropertyUserSessionIsActiveOrHeadless = 'user',
    kAudioHardwarePropertyServiceRestarted = 'srst',
    /// The hint about power. Kept, and not acted on.
    kAudioHardwarePropertyPowerHint = 'powh',
    /// The objects of processes with audio: this one's.
    kAudioHardwarePropertyProcessObjectList = 'prs#',
    /// Finds the object of the process whose ID is in the qualifier.
    kAudioHardwarePropertyTranslatePIDToProcessObject = 'id2p',
    /// The taps there are: none.
    kAudioHardwarePropertyTapList = 'tps#',
    /// Finds a tap by the UID in the qualifier.
    kAudioHardwarePropertyTranslateUIDToTap = 'uidt'
};
#else

enum {
    /// The devices there are, as a list of objects.
    kAudioHardwarePropertyDevices = 'dev#',
    /// The device that programs record from if they don't choose one. Unknown if there is none.
    kAudioHardwarePropertyDefaultInputDevice = 'dIn ',
    /// The device that programs play on if they don't choose one.
    kAudioHardwarePropertyDefaultOutputDevice = 'dOut',
    /// The device for alerts and other sounds of the system.
    kAudioHardwarePropertyDefaultSystemOutputDevice = 'sOut',
    /// Finds a device by the UID in the qualifier, a string.
    kAudioHardwarePropertyTranslateUIDToDevice = 'uidd',
    /// Whether devices should mix their channels into one. Kept, and not acted on.
    kAudioHardwarePropertyMixStereoToMono = 'stmo',
    /// The plug-ins there are: none.
    kAudioHardwarePropertyPlugInList = 'plg#',
    /// Finds a plug-in by the bundle identifier in the qualifier.
    kAudioHardwarePropertyTranslateBundleIDToPlugIn = 'bidp',
    /// The managers of transports there are: none.
    kAudioHardwarePropertyTransportManagerList = 'tmg#',
    /// Finds a manager of a transport by the bundle identifier in the qualifier.
    kAudioHardwarePropertyTranslateBundleIDToTransportManager = 'tmbi',
    /// The boxes there are: none.
    kAudioHardwarePropertyBoxList = 'box#',
    /// Finds a box by the UID in the qualifier.
    kAudioHardwarePropertyTranslateUIDToBox = 'uidb',
    /// The clocks there are: none.
    kAudioHardwarePropertyClockDeviceList = 'clk#',
    /// Finds a clock by the UID in the qualifier.
    kAudioHardwarePropertyTranslateUIDToClockDevice = 'uidc',
    /// Whether this process is the first of those that share its audio.
    kAudioHardwarePropertyProcessIsMain = 'main',
    /// Whether the hardware is being set up or taken down.
    kAudioHardwarePropertyIsInitingOrExiting = 'inot',
    /// Set by a process after it changed its user.
    kAudioHardwarePropertyUserIDChanged = 'euid',
    /// Whether this process records silence. Kept, and not acted on.
    kAudioHardwarePropertyProcessInputMute = 'pmin',
    /// Whether this process is heard. Kept, and not acted on.
    kAudioHardwarePropertyProcessIsAudible = 'pmut',
    /// Whether the machine may sleep while this process uses a device. Kept, and not acted on.
    kAudioHardwarePropertySleepingIsAllowed = 'slep',
    /// Whether the hardware may be unloaded when no device runs. Kept, and not acted on.
    kAudioHardwarePropertyUnloadingIsAllowed = 'unld',
    /// Whether this process may take a device for itself unasked. Kept, and not acted on.
    kAudioHardwarePropertyHogModeIsAllowed = 'hogr',
    /// Whether the user of this process is the one at the machine.
    kAudioHardwarePropertyUserSessionIsActiveOrHeadless = 'user',
    kAudioHardwarePropertyServiceRestarted = 'srst',
    /// The hint about power. Kept, and not acted on.
    kAudioHardwarePropertyPowerHint = 'powh',
    /// The objects of processes with audio: this one's.
    kAudioHardwarePropertyProcessObjectList = 'prs#',
    /// Finds the object of the process whose ID is in the qualifier.
    kAudioHardwarePropertyTranslatePIDToProcessObject = 'id2p',
    /// The taps there are: none.
    kAudioHardwarePropertyTapList = 'tps#',
    /// Finds a tap by the UID in the qualifier.
    kAudioHardwarePropertyTranslateUIDToTap = 'uidt'
};
#endif
/// Lets go of the hardware. Devices that nobody uses are closed already.
extern OSStatus AudioHardwareUnload(void) API_AVAILABLE(macos(10.1));
/// Puts devices together as one. Unsupported here.
extern OSStatus AudioHardwareCreateAggregateDevice(CFDictionaryRef _Nonnull inDescription, AudioObjectID * _Nonnull outDeviceID) API_AVAILABLE(macos(10.9));
/// Takes a device apart that was put together.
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
/// Called for each cycle of a device: with what was recorded, and where to put what is to be played.
typedef OSStatus (*AudioDeviceIOProc)(AudioObjectID, const AudioTimeStamp * _Nonnull, const AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull, AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull, void * _Nullable) __attribute__((nonblocking));
/// Called for each cycle of a device, as a function is.
typedef void (^AudioDeviceIOBlock)(const AudioTimeStamp * _Nonnull, const AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull, AudioBufferList * _Nonnull, const AudioTimeStamp * _Nonnull) __attribute__((nonblocking));
/// Tells a function or block from others of the same device.
typedef AudioDeviceIOProc AudioDeviceIOProcID;

/// Which streams of a device a function uses.
struct AudioHardwareIOProcStreamUsage {
    void * _Nonnull mIOProc;
    UInt32 mNumberStreams;
    UInt32 mStreamIsOn[1];
};
typedef struct AudioHardwareIOProcStreamUsage AudioHardwareIOProcStreamUsage;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// The time is one of the samples that are recorded.
    kAudioDeviceStartTimeIsInputFlag = (1 << 0),
    /// Leave the device's own wishes out of account.
    kAudioDeviceStartTimeDontConsultDeviceFlag = (1 << 1),
    /// Leave out of account what else runs.
    kAudioDeviceStartTimeDontConsultHALFlag = (1 << 2)
};
#else

enum {
    /// The time is one of the samples that are recorded.
    kAudioDeviceStartTimeIsInputFlag = (1 << 0),
    /// Leave the device's own wishes out of account.
    kAudioDeviceStartTimeDontConsultDeviceFlag = (1 << 1),
    /// Leave out of account what else runs.
    kAudioDeviceStartTimeDontConsultHALFlag = (1 << 2)
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioDevicePropertyPlugIn = 'plug',
    kAudioDevicePropertyDeviceHasChanged = 'diff',
    /// Whether any process uses the device. Only this one is known here.
    kAudioDevicePropertyDeviceIsRunningSomewhere = 'gone',
    /// Changes when a cycle took too long.
    kAudioDeviceProcessorOverload = 'over',
    kAudioDevicePropertyIOStoppedAbnormally = 'stpd',
    /// The process that has the device to itself, or -1. Setting it takes the device, or gives it back.
    kAudioDevicePropertyHogMode = 'oink',
    /// How many frames there are to a cycle.
    kAudioDevicePropertyBufferFrameSize = 'fsiz',
    /// The least and the most frames a cycle can have.
    kAudioDevicePropertyBufferFrameSizeRange = 'fsz#',
    kAudioDevicePropertyUsesVariableBufferFrameSizes = 'vfsz',
    /// How much of a cycle's time there is for the functions, up to 1.
    kAudioDevicePropertyIOCycleUsage = 'ncyc',
    /// The streams of a scope, as a list of buffers with their channels and no memory.
    kAudioDevicePropertyStreamConfiguration = 'slay',
    kAudioDevicePropertyIOProcStreamUsage = 'suse',
    /// The rate the device really runs at.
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
    /// Whether any process uses the device. Only this one is known here.
    kAudioDevicePropertyDeviceIsRunningSomewhere = 'gone',
    /// Changes when a cycle took too long.
    kAudioDeviceProcessorOverload = 'over',
    kAudioDevicePropertyIOStoppedAbnormally = 'stpd',
    /// The process that has the device to itself, or -1. Setting it takes the device, or gives it back.
    kAudioDevicePropertyHogMode = 'oink',
    /// How many frames there are to a cycle.
    kAudioDevicePropertyBufferFrameSize = 'fsiz',
    /// The least and the most frames a cycle can have.
    kAudioDevicePropertyBufferFrameSizeRange = 'fsz#',
    kAudioDevicePropertyUsesVariableBufferFrameSizes = 'vfsz',
    /// How much of a cycle's time there is for the functions, up to 1.
    kAudioDevicePropertyIOCycleUsage = 'ncyc',
    /// The streams of a scope, as a list of buffers with their channels and no memory.
    kAudioDevicePropertyStreamConfiguration = 'slay',
    kAudioDevicePropertyIOProcStreamUsage = 'suse',
    /// The rate the device really runs at.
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
/// Adds a function for the cycles of a device, under an ID of its own.
extern OSStatus AudioDeviceCreateIOProcID(AudioObjectID inDevice, AudioDeviceIOProc _Nonnull inProc, void * _Nullable inClientData, AudioDeviceIOProcID _Nullable * _Nonnull outIOProcID) API_AVAILABLE(macos(10.5));
/// Adds a block for the cycles of a device, which is called on a queue if there is one.
extern OSStatus AudioDeviceCreateIOProcIDWithBlock(AudioDeviceIOProcID _Nullable * _Nonnull outIOProcID, AudioObjectID inDevice, dispatch_queue_t _Nullable inDispatchQueue, AudioDeviceIOBlock _Nonnull inIOBlock) API_AVAILABLE(macos(10.7));
/// Stops and removes a function or block.
extern OSStatus AudioDeviceDestroyIOProcID(AudioObjectID inDevice, AudioDeviceIOProcID _Nonnull inIOProcID) API_AVAILABLE(macos(10.5));
/// Starts calling a function, and starts the device if it doesn't run. Without an ID it only does the latter.
extern OSStatus AudioDeviceStart(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID) API_AVAILABLE(macos(10.0));
/// Starts calling a function at a time, on a device that runs already. The time is changed to the one it will be.
extern OSStatus AudioDeviceStartAtTime(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID, AudioTimeStamp * _Nonnull ioRequestedStartTime, UInt32 inFlags) API_AVAILABLE(macos(10.3));
/// Stops calling a function, and stops the device if it was the last. The function has returned for good after that.
extern OSStatus AudioDeviceStop(AudioObjectID inDevice, AudioDeviceIOProcID _Nullable inProcID) API_AVAILABLE(macos(10.0));
/// The time of a device that runs.
extern OSStatus AudioDeviceGetCurrentTime(AudioObjectID inDevice, AudioTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.0));
/// Turns samples of a device that runs into the time of the host's clock, or the other way round.
extern OSStatus AudioDeviceTranslateTime(AudioObjectID inDevice, const AudioTimeStamp * _Nonnull inTime, AudioTimeStamp * _Nonnull outTime) API_AVAILABLE(macos(10.0));
/// The first time from the one asked for on that a function can start at.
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
    /// The class of the object of a process.
    kAudioProcessClassID = 'clnt'
};
#else

enum {
    /// The class of the object of a process.
    kAudioProcessClassID = 'clnt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    /// The ID of the process.
    kAudioProcessPropertyPID = 'ppid',
    /// The bundle identifier of the process, as a string to release.
    kAudioProcessPropertyBundleID = 'pbid',
    /// The devices that the process uses.
    kAudioProcessPropertyDevices = 'pdv#',
    /// Whether the process plays or records.
    kAudioProcessPropertyIsRunning = 0x7069723f,
    /// Whether the process records.
    kAudioProcessPropertyIsRunningInput = 'piri',
    /// Whether the process plays.
    kAudioProcessPropertyIsRunningOutput = 'piro'
};
#else

enum {
    /// The ID of the process.
    kAudioProcessPropertyPID = 'ppid',
    /// The bundle identifier of the process, as a string to release.
    kAudioProcessPropertyBundleID = 'pbid',
    /// The devices that the process uses.
    kAudioProcessPropertyDevices = 'pdv#',
    /// Whether the process plays or records.
    kAudioProcessPropertyIsRunning = 0x7069723f,
    /// Whether the process records.
    kAudioProcessPropertyIsRunningInput = 'piri',
    /// Whether the process plays.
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
