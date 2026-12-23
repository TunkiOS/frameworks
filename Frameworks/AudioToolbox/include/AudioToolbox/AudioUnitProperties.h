#pragma once
#include <os/availability.h>
#include <AudioToolbox/AUComponent.h>
#include <os/workgroup.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitScope {
    kAudioUnitScope_Global = 0,
    kAudioUnitScope_Input = 1,
    kAudioUnitScope_Output = 2,
    kAudioUnitScope_Group = 3,
    kAudioUnitScope_Part = 4,
    kAudioUnitScope_Note = 5,
    kAudioUnitScope_Layer = 6,
    kAudioUnitScope_LayerItem = 7
};
#else

enum {
    kAudioUnitScope_Global = 0,
    kAudioUnitScope_Input = 1,
    kAudioUnitScope_Output = 2,
    kAudioUnitScope_Group = 3,
    kAudioUnitScope_Part = 4,
    kAudioUnitScope_Note = 5,
    kAudioUnitScope_Layer = 6,
    kAudioUnitScope_LayerItem = 7
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    /// All settings of a unit as a property list, to be kept and set again.
    kAudioUnitProperty_ClassInfo = 0,
    /// Leads an output of another unit to an input.
    kAudioUnitProperty_MakeConnection = 1,
    /// The sample rate of a side.
    kAudioUnitProperty_SampleRate = 2,
    /// The numbers of all parameters of a part.
    kAudioUnitProperty_ParameterList = 3,
    /// What one parameter is for.
    kAudioUnitProperty_ParameterInfo = 4,
    kAudioUnitProperty_CPULoad = 6,
    /// The format of a side.
    kAudioUnitProperty_StreamFormat = 8,
    /// How many inputs, outputs or groups there are.
    kAudioUnitProperty_ElementCount = 11,
    /// How many seconds sound takes to get through.
    kAudioUnitProperty_Latency = 12,
    /// Which numbers of channels go together.
    kAudioUnitProperty_SupportedNumChannels = 13,
    /// The most frames that are made at once.
    kAudioUnitProperty_MaximumFramesPerSlice = 14,
    kAudioUnitProperty_ParameterValueStrings = 16,
    kAudioUnitProperty_AudioChannelLayout = 19,
    kAudioUnitProperty_TailTime = 20,
    kAudioUnitProperty_BypassEffect = 21,
    /// What went wrong in a slice since this was asked last.
    kAudioUnitProperty_LastRenderError = 22,
    /// The function that gives an input its sound.
    kAudioUnitProperty_SetRenderCallback = 23,
    /// The settings that a unit brings along.
    kAudioUnitProperty_FactoryPresets = 24,
    kAudioUnitProperty_RenderQuality = 26,
    kAudioUnitProperty_HostCallbacks = 27,
    kAudioUnitProperty_InPlaceProcessing = 29,
    kAudioUnitProperty_ElementName = 30,
    kAudioUnitProperty_SupportedChannelLayoutTags = 32,
    /// The setting that was chosen last.
    kAudioUnitProperty_PresentPreset = 36,
    kAudioUnitProperty_DependentParameters = 45,
    kAudioUnitProperty_InputSamplesInOutput = 49,
    kAudioUnitProperty_ShouldAllocateBuffer = 51,
    kAudioUnitProperty_FrequencyResponse = 52,
    kAudioUnitProperty_ParameterHistoryInfo = 53,
    kAudioUnitProperty_NickName = 54,
    kAudioUnitProperty_OfflineRender = 37,
    kAudioUnitProperty_ParameterIDName = 34,
    kAudioUnitProperty_ParameterStringFromValue = 33,
    kAudioUnitProperty_ParameterClumpName = 35,
    kAudioUnitProperty_ParameterValueFromString = 38,
    kAudioUnitProperty_ContextName = 25,
    kAudioUnitProperty_PresentationLatency = 40,
    kAudioUnitProperty_ClassInfoFromDocument = 50,
    kAudioUnitProperty_RequestViewController = 56,
    kAudioUnitProperty_ParametersForOverview = 57,
    kAudioUnitProperty_SupportsMPE = 58,
    kAudioUnitProperty_RenderContextObserver __attribute__((availability(swift, unavailable, message="Not available in Swift."))) = 60,
    kAudioUnitProperty_LastRenderSampleTime = 61,
    kAudioUnitProperty_LoadedOutOfProcess = 62,
    kAudioUnitProperty_FastDispatch = 5,
    kAudioUnitProperty_SetExternalBuffer = 15,
    kAudioUnitProperty_GetUIComponentList = 18,
    kAudioUnitProperty_CocoaUI = 31,
    kAudioUnitProperty_IconLocation = 39,
    kAudioUnitProperty_AUHostIdentifier = 46,
    kAudioUnitProperty_MIDIOutputCallbackInfo = 47,
    kAudioUnitProperty_MIDIOutputCallback = 48,
    kAudioUnitProperty_MIDIOutputEventListCallback = 63,
    kAudioUnitProperty_AudioUnitMIDIProtocol = 64,
    kAudioUnitProperty_HostMIDIProtocol = 65,
    kAudioUnitProperty_MIDIOutputBufferSizeHint = 66
};
#else

enum {
    /// All settings of a unit as a property list, to be kept and set again.
    kAudioUnitProperty_ClassInfo = 0,
    /// Leads an output of another unit to an input.
    kAudioUnitProperty_MakeConnection = 1,
    /// The sample rate of a side.
    kAudioUnitProperty_SampleRate = 2,
    /// The numbers of all parameters of a part.
    kAudioUnitProperty_ParameterList = 3,
    /// What one parameter is for.
    kAudioUnitProperty_ParameterInfo = 4,
    kAudioUnitProperty_CPULoad = 6,
    /// The format of a side.
    kAudioUnitProperty_StreamFormat = 8,
    /// How many inputs, outputs or groups there are.
    kAudioUnitProperty_ElementCount = 11,
    /// How many seconds sound takes to get through.
    kAudioUnitProperty_Latency = 12,
    /// Which numbers of channels go together.
    kAudioUnitProperty_SupportedNumChannels = 13,
    /// The most frames that are made at once.
    kAudioUnitProperty_MaximumFramesPerSlice = 14,
    kAudioUnitProperty_ParameterValueStrings = 16,
    kAudioUnitProperty_AudioChannelLayout = 19,
    kAudioUnitProperty_TailTime = 20,
    kAudioUnitProperty_BypassEffect = 21,
    /// What went wrong in a slice since this was asked last.
    kAudioUnitProperty_LastRenderError = 22,
    /// The function that gives an input its sound.
    kAudioUnitProperty_SetRenderCallback = 23,
    /// The settings that a unit brings along.
    kAudioUnitProperty_FactoryPresets = 24,
    kAudioUnitProperty_RenderQuality = 26,
    kAudioUnitProperty_HostCallbacks = 27,
    kAudioUnitProperty_InPlaceProcessing = 29,
    kAudioUnitProperty_ElementName = 30,
    kAudioUnitProperty_SupportedChannelLayoutTags = 32,
    /// The setting that was chosen last.
    kAudioUnitProperty_PresentPreset = 36,
    kAudioUnitProperty_DependentParameters = 45,
    kAudioUnitProperty_InputSamplesInOutput = 49,
    kAudioUnitProperty_ShouldAllocateBuffer = 51,
    kAudioUnitProperty_FrequencyResponse = 52,
    kAudioUnitProperty_ParameterHistoryInfo = 53,
    kAudioUnitProperty_NickName = 54,
    kAudioUnitProperty_OfflineRender = 37,
    kAudioUnitProperty_ParameterIDName = 34,
    kAudioUnitProperty_ParameterStringFromValue = 33,
    kAudioUnitProperty_ParameterClumpName = 35,
    kAudioUnitProperty_ParameterValueFromString = 38,
    kAudioUnitProperty_ContextName = 25,
    kAudioUnitProperty_PresentationLatency = 40,
    kAudioUnitProperty_ClassInfoFromDocument = 50,
    kAudioUnitProperty_RequestViewController = 56,
    kAudioUnitProperty_ParametersForOverview = 57,
    kAudioUnitProperty_SupportsMPE = 58,
    kAudioUnitProperty_RenderContextObserver __attribute__((availability(swift, unavailable, message="Not available in Swift."))) = 60,
    kAudioUnitProperty_LastRenderSampleTime = 61,
    kAudioUnitProperty_LoadedOutOfProcess = 62,
    kAudioUnitProperty_FastDispatch = 5,
    kAudioUnitProperty_SetExternalBuffer = 15,
    kAudioUnitProperty_GetUIComponentList = 18,
    kAudioUnitProperty_CocoaUI = 31,
    kAudioUnitProperty_IconLocation = 39,
    kAudioUnitProperty_AUHostIdentifier = 46,
    kAudioUnitProperty_MIDIOutputCallbackInfo = 47,
    kAudioUnitProperty_MIDIOutputCallback = 48,
    kAudioUnitProperty_MIDIOutputEventListCallback = 63,
    kAudioUnitProperty_AudioUnitMIDIProtocol = 64,
    kAudioUnitProperty_HostMIDIProtocol = 65,
    kAudioUnitProperty_MIDIOutputBufferSizeHint = 66
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_RemoteControlEventListener = 100,
    kAudioUnitProperty_IsInterAppConnected = 101,
    kAudioUnitProperty_PeerURL = 102
};
#else

enum {
    kAudioUnitProperty_RemoteControlEventListener = 100,
    kAudioUnitProperty_IsInterAppConnected = 101,
    kAudioUnitProperty_PeerURL = 102
};
#endif

#define kAUPresetVersionKey "version"
#define kAUPresetTypeKey "type"
#define kAUPresetSubtypeKey "subtype"
#define kAUPresetManufacturerKey "manufacturer"
#define kAUPresetDataKey "data"
#define kAUPresetNameKey "name"
#define kAUPresetNumberKey "preset-number"
#define kAUPresetRenderQualityKey "render-quality"
#define kAUPresetCPULoadKey "cpu-load"
#define kAUPresetElementNameKey "element-name"
#define kAUPresetExternalFileRefs "file-references"
#define kAUPresetVSTDataKey "vstdata"
#define kAUPresetVSTPresetKey "vstpreset"
#define kAUPresetMASDataKey "masdata"
#define kAUPresetPartKey "part"

/// Where an input of a unit gets its sound: an output of another.
struct AudioUnitConnection {
    AudioUnit _Nullable sourceAudioUnit;
    UInt32 sourceOutputNumber;
    UInt32 destInputNumber;
};
typedef struct AudioUnitConnection AudioUnitConnection;

/// How many channels may come in along with how many that go out.
struct AUChannelInfo {
    SInt16 inChannels;
    SInt16 outChannels;
};
typedef struct AUChannelInfo AUChannelInfo;

/// Memory that a unit should use.
struct AudioUnitExternalBuffer {
    Byte * _Nonnull buffer;
    UInt32 size;
};
typedef struct AudioUnitExternalBuffer AudioUnitExternalBuffer;

/// A function that gives sound, and what to hand it.
struct AURenderCallbackStruct {
    AURenderCallback _Nullable inputProc;
    void * _Nullable inputProcRefCon;
};
typedef struct AURenderCallbackStruct AURenderCallbackStruct;

/// A setting with a number and a name.
struct AUPreset {
    SInt32 presetNumber;
    CFStringRef _Nullable presetName;
};
typedef struct AUPreset AUPreset;

enum {
    kRenderQuality_Max = 127,
    kRenderQuality_High = 96,
    kRenderQuality_Medium = 64,
    kRenderQuality_Low = 32,
    kRenderQuality_Min = 0
};

enum {
    kNumberOfResponseFrequencies = 1024
};

struct AudioUnitFrequencyResponseBin {
    Float64 mFrequency;
    Float64 mMagnitude;
};
typedef struct AudioUnitFrequencyResponseBin AudioUnitFrequencyResponseBin;
typedef OSStatus (*HostCallback_GetBeatAndTempo)(void * _Nullable, Float64 * _Nullable, Float64 * _Nullable) __attribute__((nonblocking));
typedef OSStatus (*HostCallback_GetMusicalTimeLocation)(void * _Nullable, UInt32 * _Nullable, Float32 * _Nullable, UInt32 * _Nullable, Float64 * _Nullable) __attribute__((nonblocking));
typedef OSStatus (*HostCallback_GetTransportState)(void * _Nullable, Boolean * _Nullable, Boolean * _Nullable, Float64 * _Nullable, Boolean * _Nullable, Float64 * _Nullable, Float64 * _Nullable) __attribute__((nonblocking));
typedef OSStatus (*HostCallback_GetTransportState2)(void * _Nullable, Boolean * _Nullable, Boolean * _Nullable, Boolean * _Nullable, Float64 * _Nullable, Boolean * _Nullable, Float64 * _Nullable, Float64 * _Nullable) __attribute__((nonblocking));

/// Functions with which a unit asks for the beat and the place in the music.
struct HostCallbackInfo {
    void * _Nullable hostUserData;
    HostCallback_GetBeatAndTempo _Nullable beatAndTempoProc;
    HostCallback_GetMusicalTimeLocation _Nullable musicalTimeLocationProc;
    HostCallback_GetTransportState _Nullable transportStateProc;
    HostCallback_GetTransportState2 _Nullable transportStateProc2;
};
typedef struct HostCallbackInfo HostCallbackInfo;

struct AUDependentParameter {
    AudioUnitScope mScope;
    AudioUnitParameterID mParameterID;
};
typedef struct AUDependentParameter AUDependentParameter;

struct AudioUnitCocoaViewInfo {
    CFURLRef _Nonnull mCocoaAUViewBundleLocation;
    CFStringRef _Nonnull mCocoaAUViewClass[1];
};
typedef struct AudioUnitCocoaViewInfo AudioUnitCocoaViewInfo;

struct AUHostVersionIdentifier {
    CFStringRef _Nonnull hostName;
    UInt32 hostVersion;
};
typedef struct AUHostVersionIdentifier AUHostVersionIdentifier;
struct MIDIPacketList;
typedef OSStatus (*AUMIDIOutputCallback)(void * _Nullable, const AudioTimeStamp * _Nonnull, UInt32, const struct MIDIPacketList * _Nonnull) __attribute__((nonblocking));

struct AUMIDIOutputCallbackStruct {
    AUMIDIOutputCallback _Nonnull midiOutputCallback;
    void * _Nullable userData;
};
typedef struct AUMIDIOutputCallbackStruct AUMIDIOutputCallbackStruct;

struct AUInputSamplesInOutputCallbackStruct {
    AUInputSamplesInOutputCallback _Nonnull inputToOutputCallback;
    void * _Nullable userData;
};
typedef struct AUInputSamplesInOutputCallbackStruct AUInputSamplesInOutputCallbackStruct;

struct AudioUnitParameterHistoryInfo {
    Float32 updatesPerSecond;
    Float32 historyDurationInSeconds;
};
typedef struct AudioUnitParameterHistoryInfo AudioUnitParameterHistoryInfo;

struct __attribute__((availability(swift, unavailable, message="Not available in Swift."))) AudioUnitRenderContext {
    os_workgroup_t _Nullable workgroup;
    uint32_t reserved[6];
};
typedef struct AudioUnitRenderContext AudioUnitRenderContext __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
typedef void (^AURenderContextObserver)(const AudioUnitRenderContext * _Nonnull) __attribute__((nonblocking)) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
struct MIDIEventList;
typedef int64_t AUEventSampleTime;
typedef OSStatus (^AUMIDIEventListBlock)(AUEventSampleTime, uint8_t, const struct MIDIEventList * _Nonnull) __attribute__((nonblocking));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioUnitParameterUnit : UInt32;
typedef enum AudioUnitParameterUnit AudioUnitParameterUnit;

enum AudioUnitParameterUnit : UInt32 {
    kAudioUnitParameterUnit_Generic = 0,
    kAudioUnitParameterUnit_Indexed = 1,
    kAudioUnitParameterUnit_Boolean = 2,
    kAudioUnitParameterUnit_Percent = 3,
    kAudioUnitParameterUnit_Seconds = 4,
    kAudioUnitParameterUnit_SampleFrames = 5,
    kAudioUnitParameterUnit_Phase = 6,
    kAudioUnitParameterUnit_Rate = 7,
    kAudioUnitParameterUnit_Hertz = 8,
    kAudioUnitParameterUnit_Cents = 9,
    kAudioUnitParameterUnit_RelativeSemiTones = 10,
    kAudioUnitParameterUnit_MIDINoteNumber = 11,
    kAudioUnitParameterUnit_MIDIController = 12,
    kAudioUnitParameterUnit_Decibels = 13,
    kAudioUnitParameterUnit_LinearGain = 14,
    kAudioUnitParameterUnit_Degrees = 15,
    kAudioUnitParameterUnit_EqualPowerCrossfade = 16,
    kAudioUnitParameterUnit_MixerFaderCurve1 = 17,
    kAudioUnitParameterUnit_Pan = 18,
    kAudioUnitParameterUnit_Meters = 19,
    kAudioUnitParameterUnit_AbsoluteCents = 20,
    kAudioUnitParameterUnit_Octaves = 21,
    kAudioUnitParameterUnit_BPM = 22,
    kAudioUnitParameterUnit_Beats = 23,
    kAudioUnitParameterUnit_Milliseconds = 24,
    kAudioUnitParameterUnit_Ratio = 25,
    kAudioUnitParameterUnit_CustomUnit = 26,
    kAudioUnitParameterUnit_MIDI2Controller = 27
};
#else
typedef UInt32 AudioUnitParameterUnit;

enum {
    kAudioUnitParameterUnit_Generic = 0,
    kAudioUnitParameterUnit_Indexed = 1,
    kAudioUnitParameterUnit_Boolean = 2,
    kAudioUnitParameterUnit_Percent = 3,
    kAudioUnitParameterUnit_Seconds = 4,
    kAudioUnitParameterUnit_SampleFrames = 5,
    kAudioUnitParameterUnit_Phase = 6,
    kAudioUnitParameterUnit_Rate = 7,
    kAudioUnitParameterUnit_Hertz = 8,
    kAudioUnitParameterUnit_Cents = 9,
    kAudioUnitParameterUnit_RelativeSemiTones = 10,
    kAudioUnitParameterUnit_MIDINoteNumber = 11,
    kAudioUnitParameterUnit_MIDIController = 12,
    kAudioUnitParameterUnit_Decibels = 13,
    kAudioUnitParameterUnit_LinearGain = 14,
    kAudioUnitParameterUnit_Degrees = 15,
    kAudioUnitParameterUnit_EqualPowerCrossfade = 16,
    kAudioUnitParameterUnit_MixerFaderCurve1 = 17,
    kAudioUnitParameterUnit_Pan = 18,
    kAudioUnitParameterUnit_Meters = 19,
    kAudioUnitParameterUnit_AbsoluteCents = 20,
    kAudioUnitParameterUnit_Octaves = 21,
    kAudioUnitParameterUnit_BPM = 22,
    kAudioUnitParameterUnit_Beats = 23,
    kAudioUnitParameterUnit_Milliseconds = 24,
    kAudioUnitParameterUnit_Ratio = 25,
    kAudioUnitParameterUnit_CustomUnit = 26,
    kAudioUnitParameterUnit_MIDI2Controller = 27
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioUnitParameterOptions : UInt32;
typedef enum AudioUnitParameterOptions AudioUnitParameterOptions;

enum AudioUnitParameterOptions : UInt32 {
    kAudioUnitParameterFlag_CFNameRelease = (1UL << 4),
    kAudioUnitParameterFlag_OmitFromPresets = (1UL << 13),
    kAudioUnitParameterFlag_PlotHistory = (1UL << 14),
    kAudioUnitParameterFlag_MeterReadOnly = (1UL << 15),
    kAudioUnitParameterFlag_DisplayMask = (7UL << 16) | (1UL << 22),
    kAudioUnitParameterFlag_DisplaySquareRoot = (1UL << 16),
    kAudioUnitParameterFlag_DisplaySquared = (2UL << 16),
    kAudioUnitParameterFlag_DisplayCubed = (3UL << 16),
    kAudioUnitParameterFlag_DisplayCubeRoot = (4UL << 16),
    kAudioUnitParameterFlag_DisplayExponential = (5UL << 16),
    kAudioUnitParameterFlag_HasClump = (1UL << 20),
    kAudioUnitParameterFlag_ValuesHaveStrings = (1UL << 21),
    kAudioUnitParameterFlag_DisplayLogarithmic = (1UL << 22),
    kAudioUnitParameterFlag_IsHighResolution = (1UL << 23),
    kAudioUnitParameterFlag_NonRealTime = (1UL << 24),
    kAudioUnitParameterFlag_CanRamp = (1UL << 25),
    kAudioUnitParameterFlag_ExpertMode = (1UL << 26),
    kAudioUnitParameterFlag_HasCFNameString = (1UL << 27),
    kAudioUnitParameterFlag_IsGlobalMeta = (1UL << 28),
    kAudioUnitParameterFlag_IsElementMeta = (1UL << 29),
    kAudioUnitParameterFlag_IsReadable = (1UL << 30),
    kAudioUnitParameterFlag_IsWritable = (1UL << 31)
};
#else
typedef UInt32 AudioUnitParameterOptions;

enum {
    kAudioUnitParameterFlag_CFNameRelease = (1UL << 4),
    kAudioUnitParameterFlag_OmitFromPresets = (1UL << 13),
    kAudioUnitParameterFlag_PlotHistory = (1UL << 14),
    kAudioUnitParameterFlag_MeterReadOnly = (1UL << 15),
    kAudioUnitParameterFlag_DisplayMask = (7UL << 16) | (1UL << 22),
    kAudioUnitParameterFlag_DisplaySquareRoot = (1UL << 16),
    kAudioUnitParameterFlag_DisplaySquared = (2UL << 16),
    kAudioUnitParameterFlag_DisplayCubed = (3UL << 16),
    kAudioUnitParameterFlag_DisplayCubeRoot = (4UL << 16),
    kAudioUnitParameterFlag_DisplayExponential = (5UL << 16),
    kAudioUnitParameterFlag_HasClump = (1UL << 20),
    kAudioUnitParameterFlag_ValuesHaveStrings = (1UL << 21),
    kAudioUnitParameterFlag_DisplayLogarithmic = (1UL << 22),
    kAudioUnitParameterFlag_IsHighResolution = (1UL << 23),
    kAudioUnitParameterFlag_NonRealTime = (1UL << 24),
    kAudioUnitParameterFlag_CanRamp = (1UL << 25),
    kAudioUnitParameterFlag_ExpertMode = (1UL << 26),
    kAudioUnitParameterFlag_HasCFNameString = (1UL << 27),
    kAudioUnitParameterFlag_IsGlobalMeta = (1UL << 28),
    kAudioUnitParameterFlag_IsElementMeta = (1UL << 29),
    kAudioUnitParameterFlag_IsReadable = (1UL << 30),
    kAudioUnitParameterFlag_IsWritable = (1UL << 31)
};
#endif

/// What a parameter is for, and which values it takes.
struct AudioUnitParameterInfo {
    char name[52];
    CFStringRef _Nullable unitName;
    UInt32 clumpID;
    CFStringRef _Nullable cfNameString;
    AudioUnitParameterUnit unit;
    AudioUnitParameterValue minValue;
    AudioUnitParameterValue maxValue;
    AudioUnitParameterValue defaultValue;
    AudioUnitParameterOptions flags;
};
typedef struct AudioUnitParameterInfo AudioUnitParameterInfo;

enum {
    kAudioUnitClumpID_System = 0
};

enum {
    kAudioUnitParameterName_Full = -1
};

struct AudioUnitParameterNameInfo {
    AudioUnitParameterID inID;
    SInt32 inDesiredLength;
    CFStringRef _Nullable outName;
};
typedef struct AudioUnitParameterNameInfo AudioUnitParameterNameInfo;
typedef struct AudioUnitParameterNameInfo AudioUnitParameterIDName;

/// Asks for the text of a parameter's value.
struct AudioUnitParameterStringFromValue {
    AudioUnitParameterID inParamID;
    const AudioUnitParameterValue * _Nonnull inValue;
    CFStringRef _Nullable outString;
};
typedef struct AudioUnitParameterStringFromValue AudioUnitParameterStringFromValue;

/// Asks for the value that a text stands for.
struct AudioUnitParameterValueFromString {
    AudioUnitParameterID inParamID;
    CFStringRef _Nonnull inString;
    AudioUnitParameterValue outValue;
};
typedef struct AudioUnitParameterValueFromString AudioUnitParameterValueFromString;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioUnitRemoteControlEvent : UInt32;
typedef enum AudioUnitRemoteControlEvent AudioUnitRemoteControlEvent;

enum AudioUnitRemoteControlEvent : UInt32 {
    kAudioUnitRemoteControlEvent_TogglePlayPause = 1,
    kAudioUnitRemoteControlEvent_ToggleRecord = 2,
    kAudioUnitRemoteControlEvent_Rewind = 3
};
#else
typedef UInt32 AudioUnitRemoteControlEvent;

enum {
    kAudioUnitRemoteControlEvent_TogglePlayPause = 1,
    kAudioUnitRemoteControlEvent_ToggleRecord = 2,
    kAudioUnitRemoteControlEvent_Rewind = 3
};
#endif
typedef void (^AudioUnitRemoteControlEventListener)(AudioUnitRemoteControlEvent);

#define kAudioUnitConfigurationInfo_HasCustomView "HasCustomView"
#define kAudioUnitConfigurationInfo_ChannelConfigurations "ChannelConfigurations"
#define kAudioUnitConfigurationInfo_InitialInputs "InitialInputs"
#define kAudioUnitConfigurationInfo_InitialOutputs "InitialOutputs"
#define kAudioUnitConfigurationInfo_IconURL "IconURL"
#define kAudioUnitConfigurationInfo_BusCountWritable "BusCountWritable"
#define kAudioUnitConfigurationInfo_SupportedChannelLayoutTags "SupportedChannelLayoutTags"
#define kAudioUnitConfigurationInfo_MIDIProtocol "MIDIProtocol"
#define kAudioUnitConfigurationInfo_MigrateFromPlugin "MigrateFromPlugin"
#define kAudioUnitConfigurationInfo_AvailableArchitectures "AvailableArchitectures"
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_AllParameterMIDIMappings = 41,
    kAudioUnitProperty_AddParameterMIDIMapping = 42,
    kAudioUnitProperty_RemoveParameterMIDIMapping = 43,
    kAudioUnitProperty_HotMapParameterMIDIMapping = 44
};
#else

enum {
    kAudioUnitProperty_AllParameterMIDIMappings = 41,
    kAudioUnitProperty_AddParameterMIDIMapping = 42,
    kAudioUnitProperty_RemoveParameterMIDIMapping = 43,
    kAudioUnitProperty_HotMapParameterMIDIMapping = 44
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AUParameterMIDIMappingFlags : UInt32;
typedef enum AUParameterMIDIMappingFlags AUParameterMIDIMappingFlags;

enum AUParameterMIDIMappingFlags : UInt32 {
    kAUParameterMIDIMapping_AnyChannelFlag = (1L << 0),
    kAUParameterMIDIMapping_AnyNoteFlag = (1L << 1),
    kAUParameterMIDIMapping_SubRange = (1L << 2),
    kAUParameterMIDIMapping_Toggle = (1L << 3),
    kAUParameterMIDIMapping_Bipolar = (1L << 4),
    kAUParameterMIDIMapping_Bipolar_On = (1L << 5)
};
#else
typedef UInt32 AUParameterMIDIMappingFlags;

enum {
    kAUParameterMIDIMapping_AnyChannelFlag = (1L << 0),
    kAUParameterMIDIMapping_AnyNoteFlag = (1L << 1),
    kAUParameterMIDIMapping_SubRange = (1L << 2),
    kAUParameterMIDIMapping_Toggle = (1L << 3),
    kAUParameterMIDIMapping_Bipolar = (1L << 4),
    kAUParameterMIDIMapping_Bipolar_On = (1L << 5)
};
#endif

struct AUParameterMIDIMapping {
    AudioUnitScope mScope;
    AudioUnitElement mElement;
    AudioUnitParameterID mParameterID;
    AUParameterMIDIMappingFlags mFlags;
    AudioUnitParameterValue mSubRangeMin;
    AudioUnitParameterValue mSubRangeMax;
    UInt8 mStatus;
    UInt8 mData1;
    UInt8 reserved1;
    UInt8 reserved2;
    UInt32 reserved3;
};
typedef struct AUParameterMIDIMapping AUParameterMIDIMapping;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kMusicDeviceProperty_MIDIXMLNames = 1006,
    kMusicDeviceProperty_PartGroup = 1010,
    kMusicDeviceProperty_DualSchedulingMode = 1013,
    kMusicDeviceProperty_SupportsStartStopNote = 1014
};
#else

enum {
    kMusicDeviceProperty_MIDIXMLNames = 1006,
    kMusicDeviceProperty_PartGroup = 1010,
    kMusicDeviceProperty_DualSchedulingMode = 1013,
    kMusicDeviceProperty_SupportsStartStopNote = 1014
};
#endif

enum {
    kMusicDeviceSampleFrameMask_SampleOffset = 16777215,
    kMusicDeviceSampleFrameMask_IsScheduled = 16777216
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitOfflineProperty_InputSize = 3020,
    kAudioUnitOfflineProperty_OutputSize = 3021,
    kAudioUnitOfflineProperty_StartOffset = 3022,
    kAudioUnitOfflineProperty_PreflightRequirements = 3023,
    kAudioUnitOfflineProperty_PreflightName = 3024
};
#else

enum {
    kAudioUnitOfflineProperty_InputSize = 3020,
    kAudioUnitOfflineProperty_OutputSize = 3021,
    kAudioUnitOfflineProperty_StartOffset = 3022,
    kAudioUnitOfflineProperty_PreflightRequirements = 3023,
    kAudioUnitOfflineProperty_PreflightName = 3024
};
#endif

enum {
    kOfflinePreflight_NotRequired = 0,
    kOfflinePreflight_Optional = 1,
    kOfflinePreflight_Required = 2
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos) : AudioUnitPropertyID {
    kAudioUnitProperty_DistanceAttenuationData = 3600
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos) {
    kAudioUnitProperty_DistanceAttenuationData = 3600
};
#endif

/// How sounds get softer with their distance.
struct AUDistanceAttenuationData {
    UInt32 inNumberOfPairs;
    struct {
        Float32 inDistance;
        Float32 outGain;
    } pairs[1];
};
typedef struct AUDistanceAttenuationData AUDistanceAttenuationData API_DEPRECATED("No longer supported.", macos(10.5, 10.11)) API_UNAVAILABLE(ios, watchos, tvos);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitMigrateProperty_FromPlugin = 4000,
    kAudioUnitMigrateProperty_OldAutomation = 4001
};
#else

enum {
    kAudioUnitMigrateProperty_FromPlugin = 4000,
    kAudioUnitMigrateProperty_OldAutomation = 4001
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kOtherPluginFormat_Undefined = 0,
    kOtherPluginFormat_kMAS = 1,
    kOtherPluginFormat_kVST = 2,
    kOtherPluginFormat_AU = 3
};
#else

enum {
    kOtherPluginFormat_Undefined = 0,
    kOtherPluginFormat_kMAS = 1,
    kOtherPluginFormat_kVST = 2,
    kOtherPluginFormat_AU = 3
};
#endif

struct AudioUnitOtherPluginDesc {
    UInt32 format;
    AudioClassDescription plugin;
};
typedef struct AudioUnitOtherPluginDesc AudioUnitOtherPluginDesc;

struct AudioUnitParameterValueTranslation {
    AudioUnitOtherPluginDesc otherDesc;
    UInt32 otherParamID;
    Float32 otherValue;
    AudioUnitParameterID auParamID;
    AudioUnitParameterValue auValue;
};
typedef struct AudioUnitParameterValueTranslation AudioUnitParameterValueTranslation;

struct AudioUnitPresetMAS_SettingData {
    UInt32 isStockSetting;
    UInt32 settingID;
    UInt32 dataLen;
    UInt8 data[1];
};
typedef struct AudioUnitPresetMAS_SettingData AudioUnitPresetMAS_SettingData;

struct AudioUnitPresetMAS_Settings {
    UInt32 manufacturerID;
    UInt32 effectID;
    UInt32 variantID;
    UInt32 settingsVersion;
    UInt32 numberOfSettings;
    AudioUnitPresetMAS_SettingData settings[1];
};
typedef struct AudioUnitPresetMAS_Settings AudioUnitPresetMAS_Settings;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_SampleRateConverterComplexity = 3014
};
#else

enum {
    kAudioUnitProperty_SampleRateConverterComplexity = 3014
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSampleRateConverterComplexity_Linear = 'line',
    kAudioUnitSampleRateConverterComplexity_Normal = 'norm',
    kAudioUnitSampleRateConverterComplexity_Mastering = 'bats'
};
#else

enum {
    kAudioUnitSampleRateConverterComplexity_Linear = 'line',
    kAudioUnitSampleRateConverterComplexity_Normal = 'norm',
    kAudioUnitSampleRateConverterComplexity_Mastering = 'bats'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioOutputUnitProperty_CurrentDevice = 2000,
    kAudioOutputUnitProperty_IsRunning = 2001,
    kAudioOutputUnitProperty_ChannelMap = 2002,
    kAudioOutputUnitProperty_EnableIO = 2003,
    kAudioOutputUnitProperty_StartTime = 2004,
    kAudioOutputUnitProperty_SetInputCallback = 2005,
    kAudioOutputUnitProperty_HasIO = 2006,
    kAudioOutputUnitProperty_StartTimestampsAtZero = 2007,
    kAudioOutputUnitProperty_OSWorkgroup __attribute__((availability(swift, unavailable, message="Not available in Swift."))) = 2015,
    kAudioOutputUnitProperty_IntendedSpatialExperience API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private)) = 2016
};
#else

enum {
    kAudioOutputUnitProperty_CurrentDevice = 2000,
    kAudioOutputUnitProperty_IsRunning = 2001,
    kAudioOutputUnitProperty_ChannelMap = 2002,
    kAudioOutputUnitProperty_EnableIO = 2003,
    kAudioOutputUnitProperty_StartTime = 2004,
    kAudioOutputUnitProperty_SetInputCallback = 2005,
    kAudioOutputUnitProperty_HasIO = 2006,
    kAudioOutputUnitProperty_StartTimestampsAtZero = 2007,
    kAudioOutputUnitProperty_OSWorkgroup __attribute__((availability(swift, unavailable, message="Not available in Swift."))) = 2015,
    kAudioOutputUnitProperty_IntendedSpatialExperience API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, watchos, tvos, macos) __attribute__((swift_private)) = 2016
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioOutputUnitProperty_MIDICallbacks = 2010,
    kAudioOutputUnitProperty_HostReceivesRemoteControlEvents = 2011,
    kAudioOutputUnitProperty_RemoteControlToHost = 2012,
    kAudioOutputUnitProperty_HostTransportState = 2013,
    kAudioOutputUnitProperty_NodeComponentDescription = 2014
};
#else

enum {
    kAudioOutputUnitProperty_MIDICallbacks = 2010,
    kAudioOutputUnitProperty_HostReceivesRemoteControlEvents = 2011,
    kAudioOutputUnitProperty_RemoteControlToHost = 2012,
    kAudioOutputUnitProperty_HostTransportState = 2013,
    kAudioOutputUnitProperty_NodeComponentDescription = 2014
};
#endif

struct AudioOutputUnitMIDICallbacks {
    void * _Nullable userData;
    void (* _Nonnull MIDIEventProc)(void * _Nullable, UInt32, UInt32, UInt32, UInt32);
    void (* _Nonnull MIDISysExProc)(void * _Nullable, const UInt8 * _Nonnull, UInt32);
};
typedef struct AudioOutputUnitMIDICallbacks AudioOutputUnitMIDICallbacks;

/// When an output unit should start.
struct AudioOutputUnitStartAtTimeParams {
    AudioTimeStamp mTimestamp;
    UInt32 mFlags;
};
typedef struct AudioOutputUnitStartAtTimeParams AudioOutputUnitStartAtTimeParams;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUVoiceIOProperty_BypassVoiceProcessing = 2100,
    kAUVoiceIOProperty_VoiceProcessingEnableAGC = 2101,
    kAUVoiceIOProperty_MuteOutput = 2104
};
#else

enum {
    kAUVoiceIOProperty_BypassVoiceProcessing = 2100,
    kAUVoiceIOProperty_VoiceProcessingEnableAGC = 2101,
    kAUVoiceIOProperty_MuteOutput = 2104
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUVoiceIOSpeechActivityEvent : UInt32;
typedef enum AUVoiceIOSpeechActivityEvent AUVoiceIOSpeechActivityEvent;

enum AUVoiceIOSpeechActivityEvent : UInt32 {
    kAUVoiceIOSpeechActivityHasStarted = 0,
    kAUVoiceIOSpeechActivityHasEnded = 1
};
#else
typedef UInt32 AUVoiceIOSpeechActivityEvent;

enum {
    kAUVoiceIOSpeechActivityHasStarted = 0,
    kAUVoiceIOSpeechActivityHasEnded = 1
};
#endif
typedef void (^AUVoiceIOMutedSpeechActivityEventListener)(AUVoiceIOSpeechActivityEvent);
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(ios(15.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos) : AudioUnitPropertyID {
    kAUVoiceIOProperty_MutedSpeechActivityEventListener = 2106
};
#else

enum API_AVAILABLE(ios(15.0), macos(14.0), tvos(17.0)) API_UNAVAILABLE(watchos) {
    kAUVoiceIOProperty_MutedSpeechActivityEventListener = 2106
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUVoiceIOOtherAudioDuckingLevel : UInt32;
typedef enum AUVoiceIOOtherAudioDuckingLevel AUVoiceIOOtherAudioDuckingLevel;

enum AUVoiceIOOtherAudioDuckingLevel : UInt32 {
    kAUVoiceIOOtherAudioDuckingLevelDefault = 0,
    kAUVoiceIOOtherAudioDuckingLevelMin = 10,
    kAUVoiceIOOtherAudioDuckingLevelMid = 20,
    kAUVoiceIOOtherAudioDuckingLevelMax = 30
};
#else
typedef UInt32 AUVoiceIOOtherAudioDuckingLevel;

enum {
    kAUVoiceIOOtherAudioDuckingLevelDefault = 0,
    kAUVoiceIOOtherAudioDuckingLevelMin = 10,
    kAUVoiceIOOtherAudioDuckingLevelMid = 20,
    kAUVoiceIOOtherAudioDuckingLevelMax = 30
};
#endif

struct AUVoiceIOOtherAudioDuckingConfiguration {
    Boolean mEnableAdvancedDucking;
    AUVoiceIOOtherAudioDuckingLevel mDuckingLevel;
};
typedef struct AUVoiceIOOtherAudioDuckingConfiguration AUVoiceIOOtherAudioDuckingConfiguration;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos) : AudioUnitPropertyID {
    kAUVoiceIOProperty_OtherAudioDuckingConfiguration = 2108
};
#else

enum API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos) {
    kAUVoiceIOProperty_OtherAudioDuckingConfiguration = 2108
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.7, 10.9)) : AudioUnitPropertyID {
    kAUVoiceIOProperty_VoiceProcessingQuality = 2103
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.7, 10.9)) {
    kAUVoiceIOProperty_VoiceProcessingQuality = 2103
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUNBandEQProperty_NumberOfBands = 2200,
    kAUNBandEQProperty_MaxNumberOfBands = 2201,
    kAUNBandEQProperty_BiquadCoefficients = 2203
};
#else

enum {
    kAUNBandEQProperty_NumberOfBands = 2200,
    kAUNBandEQProperty_MaxNumberOfBands = 2201,
    kAUNBandEQProperty_BiquadCoefficients = 2203
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAUVoiceIOErr_UnexpectedNumberOfInputChannels = -66784
};
#else

enum {
    kAUVoiceIOErr_UnexpectedNumberOfInputChannels = -66784
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_MeteringMode = 3007,
    kAudioUnitProperty_MatrixLevels = 3006,
    kAudioUnitProperty_MatrixDimensions = 3009,
    kAudioUnitProperty_MeterClipping = 3011,
    kAudioUnitProperty_InputAnchorTimeStamp = 3016
};
#else

enum {
    kAudioUnitProperty_MeteringMode = 3007,
    kAudioUnitProperty_MatrixLevels = 3006,
    kAudioUnitProperty_MatrixDimensions = 3009,
    kAudioUnitProperty_MeterClipping = 3011,
    kAudioUnitProperty_InputAnchorTimeStamp = 3016
};
#endif

struct AudioUnitMeterClipping {
    Float32 peakValueSinceLastCall;
    Boolean sawInfinity;
    Boolean sawNotANumber;
};
typedef struct AudioUnitMeterClipping AudioUnitMeterClipping;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_ReverbRoomType = 10,
    kAudioUnitProperty_UsesInternalReverb = 1005,
    kAudioUnitProperty_SpatializationAlgorithm = 3000,
    kAudioUnitProperty_SpatialMixerRenderingFlags = 3003,
    kAudioUnitProperty_SpatialMixerSourceMode = 3005,
    kAudioUnitProperty_SpatialMixerDistanceParams = 3010,
    kAudioUnitProperty_SpatialMixerAttenuationCurve = 3013,
    kAudioUnitProperty_SpatialMixerOutputType = 3100,
    kAudioUnitProperty_SpatialMixerPointSourceInHeadMode = 3103,
    kAudioUnitProperty_SpatialMixerEnableHeadTracking API_AVAILABLE(macos(12.3), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos) = 3111,
    kAudioUnitProperty_SpatialMixerPersonalizedHRTFMode API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 3113,
    kAudioUnitProperty_SpatialMixerAnyInputIsUsingPersonalizedHRTF API_AVAILABLE(macos(14.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 3116
};
#else

enum {
    kAudioUnitProperty_ReverbRoomType = 10,
    kAudioUnitProperty_UsesInternalReverb = 1005,
    kAudioUnitProperty_SpatializationAlgorithm = 3000,
    kAudioUnitProperty_SpatialMixerRenderingFlags = 3003,
    kAudioUnitProperty_SpatialMixerSourceMode = 3005,
    kAudioUnitProperty_SpatialMixerDistanceParams = 3010,
    kAudioUnitProperty_SpatialMixerAttenuationCurve = 3013,
    kAudioUnitProperty_SpatialMixerOutputType = 3100,
    kAudioUnitProperty_SpatialMixerPointSourceInHeadMode = 3103,
    kAudioUnitProperty_SpatialMixerEnableHeadTracking API_AVAILABLE(macos(12.3), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos, visionos) = 3111,
    kAudioUnitProperty_SpatialMixerPersonalizedHRTFMode API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 3113,
    kAudioUnitProperty_SpatialMixerAnyInputIsUsingPersonalizedHRTF API_AVAILABLE(macos(14.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 3116
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUSpatializationAlgorithm : UInt32;
typedef enum AUSpatializationAlgorithm AUSpatializationAlgorithm;

enum AUSpatializationAlgorithm : UInt32 {
    kSpatializationAlgorithm_EqualPowerPanning = 0,
    kSpatializationAlgorithm_SphericalHead = 1,
    kSpatializationAlgorithm_HRTF = 2,
    kSpatializationAlgorithm_SoundField = 3,
    kSpatializationAlgorithm_VectorBasedPanning = 4,
    kSpatializationAlgorithm_StereoPassThrough = 5,
    kSpatializationAlgorithm_HRTFHQ = 6,
    kSpatializationAlgorithm_UseOutputType = 7
};
#else
typedef UInt32 AUSpatializationAlgorithm;

enum {
    kSpatializationAlgorithm_EqualPowerPanning = 0,
    kSpatializationAlgorithm_SphericalHead = 1,
    kSpatializationAlgorithm_HRTF = 2,
    kSpatializationAlgorithm_SoundField = 3,
    kSpatializationAlgorithm_VectorBasedPanning = 4,
    kSpatializationAlgorithm_StereoPassThrough = 5,
    kSpatializationAlgorithm_HRTFHQ = 6,
    kSpatializationAlgorithm_UseOutputType = 7
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUSpatialMixerSourceMode : UInt32;
typedef enum AUSpatialMixerSourceMode AUSpatialMixerSourceMode;

enum AUSpatialMixerSourceMode : UInt32 {
    kSpatialMixerSourceMode_SpatializeIfMono = 0,
    kSpatialMixerSourceMode_Bypass = 1,
    kSpatialMixerSourceMode_PointSource = 2,
    kSpatialMixerSourceMode_AmbienceBed = 3
};
#else
typedef UInt32 AUSpatialMixerSourceMode;

enum {
    kSpatialMixerSourceMode_SpatializeIfMono = 0,
    kSpatialMixerSourceMode_Bypass = 1,
    kSpatialMixerSourceMode_PointSource = 2,
    kSpatialMixerSourceMode_AmbienceBed = 3
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUReverbRoomType : UInt32;
typedef enum AUReverbRoomType AUReverbRoomType;

enum AUReverbRoomType : UInt32 {
    kReverbRoomType_SmallRoom = 0,
    kReverbRoomType_MediumRoom = 1,
    kReverbRoomType_LargeRoom = 2,
    kReverbRoomType_MediumHall = 3,
    kReverbRoomType_LargeHall = 4,
    kReverbRoomType_Plate = 5,
    kReverbRoomType_MediumChamber = 6,
    kReverbRoomType_LargeChamber = 7,
    kReverbRoomType_Cathedral = 8,
    kReverbRoomType_LargeRoom2 = 9,
    kReverbRoomType_MediumHall2 = 10,
    kReverbRoomType_MediumHall3 = 11,
    kReverbRoomType_LargeHall2 = 12,
    kReverbRoomType_OutdoorGeneral API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) = 24
};
#else
typedef UInt32 AUReverbRoomType;

enum {
    kReverbRoomType_SmallRoom = 0,
    kReverbRoomType_MediumRoom = 1,
    kReverbRoomType_LargeRoom = 2,
    kReverbRoomType_MediumHall = 3,
    kReverbRoomType_LargeHall = 4,
    kReverbRoomType_Plate = 5,
    kReverbRoomType_MediumChamber = 6,
    kReverbRoomType_LargeChamber = 7,
    kReverbRoomType_Cathedral = 8,
    kReverbRoomType_LargeRoom2 = 9,
    kReverbRoomType_MediumHall2 = 10,
    kReverbRoomType_MediumHall3 = 11,
    kReverbRoomType_LargeHall2 = 12,
    kReverbRoomType_OutdoorGeneral API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) = 24
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUSpatialMixerAttenuationCurve : UInt32;
typedef enum AUSpatialMixerAttenuationCurve AUSpatialMixerAttenuationCurve;

enum AUSpatialMixerAttenuationCurve : UInt32 {
    kSpatialMixerAttenuationCurve_Power = 0,
    kSpatialMixerAttenuationCurve_Exponential = 1,
    kSpatialMixerAttenuationCurve_Inverse = 2,
    kSpatialMixerAttenuationCurve_Linear = 3
};
#else
typedef UInt32 AUSpatialMixerAttenuationCurve;

enum {
    kSpatialMixerAttenuationCurve_Power = 0,
    kSpatialMixerAttenuationCurve_Exponential = 1,
    kSpatialMixerAttenuationCurve_Inverse = 2,
    kSpatialMixerAttenuationCurve_Linear = 3
};
#endif

/// How sounds of a mixer get softer with their distance.
struct MixerDistanceParams {
    Float32 mReferenceDistance;
    Float32 mMaxDistance;
    Float32 mMaxAttenuation;
};
typedef struct MixerDistanceParams MixerDistanceParams;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AUSpatialMixerRenderingFlags : UInt32;
typedef enum AUSpatialMixerRenderingFlags AUSpatialMixerRenderingFlags;

enum AUSpatialMixerRenderingFlags : UInt32 {
    kSpatialMixerRenderingFlags_InterAuralDelay = (1L << 0),
    kSpatialMixerRenderingFlags_DistanceAttenuation = (1L << 2)
};
#else
typedef UInt32 AUSpatialMixerRenderingFlags;

enum {
    kSpatialMixerRenderingFlags_InterAuralDelay = (1L << 0),
    kSpatialMixerRenderingFlags_DistanceAttenuation = (1L << 2)
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUSpatialMixerPersonalizedHRTFMode : UInt32;
typedef enum AUSpatialMixerPersonalizedHRTFMode AUSpatialMixerPersonalizedHRTFMode;

enum AUSpatialMixerPersonalizedHRTFMode : UInt32 {
    kSpatialMixerPersonalizedHRTFMode_Off __attribute__((swift_name("off"))) API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 0,
    kSpatialMixerPersonalizedHRTFMode_On __attribute__((swift_name("on"))) API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 1,
    kSpatialMixerPersonalizedHRTFMode_Auto __attribute__((swift_name("auto"))) API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 2
};
#else
typedef UInt32 AUSpatialMixerPersonalizedHRTFMode;

enum {
    kSpatialMixerPersonalizedHRTFMode_Off __attribute__((swift_name("off"))) API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 0,
    kSpatialMixerPersonalizedHRTFMode_On __attribute__((swift_name("on"))) API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 1,
    kSpatialMixerPersonalizedHRTFMode_Auto __attribute__((swift_name("auto"))) API_AVAILABLE(macos(13.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos) = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUSpatialMixerOutputType : UInt32;
typedef enum AUSpatialMixerOutputType AUSpatialMixerOutputType;

enum AUSpatialMixerOutputType : UInt32 {
    kSpatialMixerOutputType_Headphones = 1,
    kSpatialMixerOutputType_BuiltInSpeakers = 2,
    kSpatialMixerOutputType_ExternalSpeakers = 3
};
#else
typedef UInt32 AUSpatialMixerOutputType;

enum {
    kSpatialMixerOutputType_Headphones = 1,
    kSpatialMixerOutputType_BuiltInSpeakers = 2,
    kSpatialMixerOutputType_ExternalSpeakers = 3
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUSpatialMixerPointSourceInHeadMode : UInt32;
typedef enum AUSpatialMixerPointSourceInHeadMode AUSpatialMixerPointSourceInHeadMode;

enum AUSpatialMixerPointSourceInHeadMode : UInt32 {
    kSpatialMixerPointSourceInHeadMode_Mono = 0,
    kSpatialMixerPointSourceInHeadMode_Bypass = 1
};
#else
typedef UInt32 AUSpatialMixerPointSourceInHeadMode;

enum {
    kSpatialMixerPointSourceInHeadMode_Mono = 0,
    kSpatialMixerPointSourceInHeadMode_Bypass = 1
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUAudioMixProperty_SpatialAudioMixMetadata API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) = 5000,
    kAUAudioMixProperty_EnableSpatialization API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) = 5001
};
#else

enum {
    kAUAudioMixProperty_SpatialAudioMixMetadata API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) = 5000,
    kAUAudioMixProperty_EnableSpatialization API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) = 5001
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) API_DEPRECATED("No longer supported.", macos(10.7, 10.11)) : AudioUnitPropertyID {
    kAudioUnitProperty_3DMixerDistanceParams = 3010,
    kAudioUnitProperty_3DMixerAttenuationCurve = 3013,
    kAudioUnitProperty_DopplerShift = 3002,
    kAudioUnitProperty_3DMixerRenderingFlags = 3003,
    kAudioUnitProperty_3DMixerDistanceAtten = 3004,
    kAudioUnitProperty_ReverbPreset = 3012
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.7, 10.11)) {
    kAudioUnitProperty_3DMixerDistanceParams = 3010,
    kAudioUnitProperty_3DMixerAttenuationCurve = 3013,
    kAudioUnitProperty_DopplerShift = 3002,
    kAudioUnitProperty_3DMixerRenderingFlags = 3003,
    kAudioUnitProperty_3DMixerDistanceAtten = 3004,
    kAudioUnitProperty_ReverbPreset = 3012
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AU3DMixerRenderingFlags : UInt32;
typedef enum AU3DMixerRenderingFlags AU3DMixerRenderingFlags;

enum AU3DMixerRenderingFlags : UInt32 {
    k3DMixerRenderingFlags_InterAuralDelay = (1L << 0),
    k3DMixerRenderingFlags_DopplerShift = (1L << 1),
    k3DMixerRenderingFlags_DistanceAttenuation = (1L << 2),
    k3DMixerRenderingFlags_DistanceFilter = (1L << 3),
    k3DMixerRenderingFlags_DistanceDiffusion = (1L << 4),
    k3DMixerRenderingFlags_LinearDistanceAttenuation = (1L << 5),
    k3DMixerRenderingFlags_ConstantReverbBlend = (1L << 6)
};
#else
typedef UInt32 AU3DMixerRenderingFlags;

enum {
    k3DMixerRenderingFlags_InterAuralDelay = (1L << 0),
    k3DMixerRenderingFlags_DopplerShift = (1L << 1),
    k3DMixerRenderingFlags_DistanceAttenuation = (1L << 2),
    k3DMixerRenderingFlags_DistanceFilter = (1L << 3),
    k3DMixerRenderingFlags_DistanceDiffusion = (1L << 4),
    k3DMixerRenderingFlags_LinearDistanceAttenuation = (1L << 5),
    k3DMixerRenderingFlags_ConstantReverbBlend = (1L << 6)
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AU3DMixerAttenuationCurve : UInt32;
typedef enum AU3DMixerAttenuationCurve AU3DMixerAttenuationCurve;

enum AU3DMixerAttenuationCurve : UInt32 {
    k3DMixerAttenuationCurve_Power = 0,
    k3DMixerAttenuationCurve_Exponential = 1,
    k3DMixerAttenuationCurve_Inverse = 2,
    k3DMixerAttenuationCurve_Linear = 3
};
#else
typedef UInt32 AU3DMixerAttenuationCurve;

enum {
    k3DMixerAttenuationCurve_Power = 0,
    k3DMixerAttenuationCurve_Exponential = 1,
    k3DMixerAttenuationCurve_Inverse = 2,
    k3DMixerAttenuationCurve_Linear = 3
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_ScheduleAudioSlice = 3300,
    kAudioUnitProperty_ScheduleStartTimeStamp = 3301,
    kAudioUnitProperty_CurrentPlayTime = 3302
};
#else

enum {
    kAudioUnitProperty_ScheduleAudioSlice = 3300,
    kAudioUnitProperty_ScheduleStartTimeStamp = 3301,
    kAudioUnitProperty_CurrentPlayTime = 3302
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AUScheduledAudioSliceFlags : UInt32;
typedef enum AUScheduledAudioSliceFlags AUScheduledAudioSliceFlags;

enum AUScheduledAudioSliceFlags : UInt32 {
    kScheduledAudioSliceFlag_Complete = 1,
    kScheduledAudioSliceFlag_BeganToRender = 2,
    kScheduledAudioSliceFlag_BeganToRenderLate = 4,
    kScheduledAudioSliceFlag_Loop = 8,
    kScheduledAudioSliceFlag_Interrupt = 16,
    kScheduledAudioSliceFlag_InterruptAtLoop = 32
};
#else
typedef UInt32 AUScheduledAudioSliceFlags;

enum {
    kScheduledAudioSliceFlag_Complete = 1,
    kScheduledAudioSliceFlag_BeganToRender = 2,
    kScheduledAudioSliceFlag_BeganToRenderLate = 4,
    kScheduledAudioSliceFlag_Loop = 8,
    kScheduledAudioSliceFlag_Interrupt = 16,
    kScheduledAudioSliceFlag_InterruptAtLoop = 32
};
#endif
struct ScheduledAudioSlice;
typedef struct ScheduledAudioSlice ScheduledAudioSlice;
typedef void (*ScheduledAudioSliceCompletionProc)(void * _Nullable, ScheduledAudioSlice * _Nonnull) __attribute__((nonblocking));

struct ScheduledAudioSlice {
    AudioTimeStamp mTimeStamp;
    ScheduledAudioSliceCompletionProc _Nullable mCompletionProc;
    void * _Nonnull mCompletionProcUserData;
    AUScheduledAudioSliceFlags mFlags;
    UInt32 mReserved;
    void * _Nullable mReserved2;
    UInt32 mNumberFrames;
    AudioBufferList * _Nonnull mBufferList;
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_ScheduledFileIDs = 3310,
    kAudioUnitProperty_ScheduledFileRegion = 3311,
    kAudioUnitProperty_ScheduledFilePrime = 3312,
    kAudioUnitProperty_ScheduledFileBufferSizeFrames = 3313,
    kAudioUnitProperty_ScheduledFileNumberBuffers = 3314
};
#else

enum {
    kAudioUnitProperty_ScheduledFileIDs = 3310,
    kAudioUnitProperty_ScheduledFileRegion = 3311,
    kAudioUnitProperty_ScheduledFilePrime = 3312,
    kAudioUnitProperty_ScheduledFileBufferSizeFrames = 3313,
    kAudioUnitProperty_ScheduledFileNumberBuffers = 3314
};
#endif
struct ScheduledAudioFileRegion;
typedef struct ScheduledAudioFileRegion ScheduledAudioFileRegion;
typedef void (*ScheduledAudioFileRegionCompletionProc)(void * _Nullable, ScheduledAudioFileRegion * _Nonnull, OSStatus);

struct ScheduledAudioFileRegion {
    AudioTimeStamp mTimeStamp;
    ScheduledAudioFileRegionCompletionProc _Nullable mCompletionProc;
    void * _Nullable mCompletionProcUserData;
    struct OpaqueAudioFileID * _Nonnull mAudioFile;
    UInt32 mLoopCount;
    SInt64 mStartFrame;
    UInt32 mFramesToPlay;
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kMusicDeviceProperty_UsesInternalReverb = kAudioUnitProperty_UsesInternalReverb,
    kMusicDeviceProperty_SoundBankData = 1008,
    kMusicDeviceProperty_StreamFromDisk = 1011,
    kMusicDeviceProperty_SoundBankFSRef = 1012
};
#else

enum {
    kMusicDeviceProperty_UsesInternalReverb = kAudioUnitProperty_UsesInternalReverb,
    kMusicDeviceProperty_SoundBankData = 1008,
    kMusicDeviceProperty_StreamFromDisk = 1011,
    kMusicDeviceProperty_SoundBankFSRef = 1012
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kMusicDeviceProperty_InstrumentName = 1001,
    kMusicDeviceProperty_InstrumentNumber = 1004
};
#else

enum {
    kMusicDeviceProperty_InstrumentName = 1001,
    kMusicDeviceProperty_InstrumentNumber = 1004
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kMusicDeviceProperty_InstrumentCount = 1000,
    kMusicDeviceProperty_BankName = 1007,
    kMusicDeviceProperty_SoundBankURL = 1100
};
#else

enum {
    kMusicDeviceProperty_InstrumentCount = 1000,
    kMusicDeviceProperty_BankName = 1007,
    kMusicDeviceProperty_SoundBankURL = 1100
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUMIDISynthProperty_EnablePreload = 4119
};
#else

enum {
    kAUMIDISynthProperty_EnablePreload = 4119
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUSamplerProperty_LoadInstrument = 4102,
    kAUSamplerProperty_LoadAudioFiles = 4101
};
#else

enum {
    kAUSamplerProperty_LoadInstrument = 4102,
    kAUSamplerProperty_LoadAudioFiles = 4101
};
#endif

struct AUSamplerInstrumentData {
    CFURLRef _Nonnull fileURL;
    UInt8 instrumentType;
    UInt8 bankMSB;
    UInt8 bankLSB;
    UInt8 presetID;
};
typedef struct AUSamplerInstrumentData AUSamplerInstrumentData;

enum {
    kInstrumentType_DLSPreset = 1,
    kInstrumentType_SF2Preset = kInstrumentType_DLSPreset,
    kInstrumentType_AUPreset = 2,
    kInstrumentType_Audiofile = 3,
    kInstrumentType_EXS24 = 4
};

enum {
    kAUSampler_DefaultPercussionBankMSB = 120,
    kAUSampler_DefaultMelodicBankMSB = 121,
    kAUSampler_DefaultBankLSB = 0
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_DeferredRendererPullSize = 3320,
    kAudioUnitProperty_DeferredRendererExtraLatency = 3321,
    kAudioUnitProperty_DeferredRendererWaitFrames = 3322
};
#else

enum {
    kAudioUnitProperty_DeferredRendererPullSize = 3320,
    kAudioUnitProperty_DeferredRendererExtraLatency = 3321,
    kAudioUnitProperty_DeferredRendererWaitFrames = 3322
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUNetReceiveProperty_Hostname = 3511,
    kAUNetReceiveProperty_Password = 3512
};
#else

enum {
    kAUNetReceiveProperty_Hostname = 3511,
    kAUNetReceiveProperty_Password = 3512
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUNetSendProperty_PortNum = 3513,
    kAUNetSendProperty_TransmissionFormat = 3514,
    kAUNetSendProperty_TransmissionFormatIndex = 3515,
    kAUNetSendProperty_ServiceName = 3516,
    kAUNetSendProperty_Disconnect = 3517,
    kAUNetSendProperty_Password = 3518
};
#else

enum {
    kAUNetSendProperty_PortNum = 3513,
    kAUNetSendProperty_TransmissionFormat = 3514,
    kAUNetSendProperty_TransmissionFormatIndex = 3515,
    kAUNetSendProperty_ServiceName = 3516,
    kAUNetSendProperty_Disconnect = 3517,
    kAUNetSendProperty_Password = 3518
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUNetSendPresetFormat_PCMFloat32 = 0,
    kAUNetSendPresetFormat_PCMInt24 = 1,
    kAUNetSendPresetFormat_PCMInt16 = 2,
    kAUNetSendPresetFormat_Lossless24 = 3,
    kAUNetSendPresetFormat_Lossless16 = 4,
    kAUNetSendPresetFormat_ULaw = 5,
    kAUNetSendPresetFormat_IMA4 = 6,
    kAUNetSendPresetFormat_AAC_128kbpspc = 7,
    kAUNetSendPresetFormat_AAC_96kbpspc = 8,
    kAUNetSendPresetFormat_AAC_80kbpspc = 9,
    kAUNetSendPresetFormat_AAC_64kbpspc = 10,
    kAUNetSendPresetFormat_AAC_48kbpspc = 11,
    kAUNetSendPresetFormat_AAC_40kbpspc = 12,
    kAUNetSendPresetFormat_AAC_32kbpspc = 13,
    kAUNetSendPresetFormat_AAC_LD_64kbpspc = 14,
    kAUNetSendPresetFormat_AAC_LD_48kbpspc = 15,
    kAUNetSendPresetFormat_AAC_LD_40kbpspc = 16,
    kAUNetSendPresetFormat_AAC_LD_32kbpspc = 17,
    kAUNetSendNumPresetFormats = 18
};
#else

enum {
    kAUNetSendPresetFormat_PCMFloat32 = 0,
    kAUNetSendPresetFormat_PCMInt24 = 1,
    kAUNetSendPresetFormat_PCMInt16 = 2,
    kAUNetSendPresetFormat_Lossless24 = 3,
    kAUNetSendPresetFormat_Lossless16 = 4,
    kAUNetSendPresetFormat_ULaw = 5,
    kAUNetSendPresetFormat_IMA4 = 6,
    kAUNetSendPresetFormat_AAC_128kbpspc = 7,
    kAUNetSendPresetFormat_AAC_96kbpspc = 8,
    kAUNetSendPresetFormat_AAC_80kbpspc = 9,
    kAUNetSendPresetFormat_AAC_64kbpspc = 10,
    kAUNetSendPresetFormat_AAC_48kbpspc = 11,
    kAUNetSendPresetFormat_AAC_40kbpspc = 12,
    kAUNetSendPresetFormat_AAC_32kbpspc = 13,
    kAUNetSendPresetFormat_AAC_LD_64kbpspc = 14,
    kAUNetSendPresetFormat_AAC_LD_48kbpspc = 15,
    kAUNetSendPresetFormat_AAC_LD_40kbpspc = 16,
    kAUNetSendPresetFormat_AAC_LD_32kbpspc = 17,
    kAUNetSendNumPresetFormats = 18
};
#endif

struct AUNumVersion {
    UInt8 nonRelRev;
    UInt8 stage;
    UInt8 minorAndBugRev;
    UInt8 majorRev;
};
typedef struct AUNumVersion AUNumVersion;

struct AUHostIdentifier {
    CFStringRef _Nonnull hostName;
    AUNumVersion hostVersion;
};
typedef struct AUHostIdentifier AUHostIdentifier;

enum {
    kAudioUnitParameterFlag_Global = (1L << 0),
    kAudioUnitParameterFlag_Input = (1L << 1),
    kAudioUnitParameterFlag_Output = (1L << 2),
    kAudioUnitParameterFlag_Group = (1L << 3)
};

enum {
    kAudioUnitParameterFlag_HasName = kAudioUnitParameterFlag_ValuesHaveStrings
};
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_SRCAlgorithm = 9,
    kAudioUnitProperty_MIDIControlMapping = 17,
    kAudioUnitProperty_CurrentPreset = 28,
    kAudioUnitProperty_ParameterValueName = kAudioUnitProperty_ParameterStringFromValue,
    kAudioUnitProperty_BusCount = kAudioUnitProperty_ElementCount,
    kAudioOfflineUnitProperty_InputSize = kAudioUnitOfflineProperty_InputSize,
    kAudioOfflineUnitProperty_OutputSize = kAudioUnitOfflineProperty_OutputSize
};
#else

enum {
    kAudioUnitProperty_SRCAlgorithm = 9,
    kAudioUnitProperty_MIDIControlMapping = 17,
    kAudioUnitProperty_CurrentPreset = 28,
    kAudioUnitProperty_ParameterValueName = kAudioUnitProperty_ParameterStringFromValue,
    kAudioUnitProperty_BusCount = kAudioUnitProperty_ElementCount,
    kAudioOfflineUnitProperty_InputSize = kAudioUnitOfflineProperty_InputSize,
    kAudioOfflineUnitProperty_OutputSize = kAudioUnitOfflineProperty_OutputSize
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSRCAlgorithm_Polyphase = 'poly',
    kAudioUnitSRCAlgorithm_MediumQuality = 'csrc'
};
#else

enum {
    kAudioUnitSRCAlgorithm_Polyphase = 'poly',
    kAudioUnitSRCAlgorithm_MediumQuality = 'csrc'
};
#endif

struct AudioUnitMIDIControlMapping {
    UInt16 midiNRPN;
    UInt8 midiControl;
    UInt8 scope;
    AudioUnitElement element;
    AudioUnitParameterID parameter;
};
typedef struct AudioUnitMIDIControlMapping AudioUnitMIDIControlMapping;

struct AudioUnitParameterValueName {
    AudioUnitParameterID inParamID;
    const Float32 * _Nonnull inValue;
    CFStringRef _Nonnull outName;
};
typedef struct AudioUnitParameterValueName AudioUnitParameterValueName;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kMusicDeviceProperty_GroupOutputBus = 1002,
    kMusicDeviceProperty_SoundBankFSSpec = 1003,
    kAudioUnitProperty_PannerMode = 3008
};
#else

enum {
    kMusicDeviceProperty_GroupOutputBus = 1002,
    kMusicDeviceProperty_SoundBankFSSpec = 1003,
    kAudioUnitProperty_PannerMode = 3008
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAudioUnitProperty_SpeakerConfiguration = 3001
};
#else

enum {
    kAudioUnitProperty_SpeakerConfiguration = 3001
};
#endif

enum {
    kSpeakerConfiguration_HeadPhones = 0,
    kSpeakerConfiguration_Stereo = 1,
    kSpeakerConfiguration_Quad = 2,
    kSpeakerConfiguration_5_0 = 3,
    kSpeakerConfiguration_5_1 = kSpeakerConfiguration_5_0
};

struct AUSamplerBankPresetData {
    CFURLRef _Nonnull bankURL;
    UInt8 bankMSB;
    UInt8 bankLSB;
    UInt8 presetID;
    UInt8 reserved;
};
typedef struct AUSamplerBankPresetData AUSamplerBankPresetData;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitPropertyID {
    kAUSamplerProperty_LoadPresetFromBank = 4100,
    kAUSamplerProperty_BankAndPreset = kAUSamplerProperty_LoadPresetFromBank
};
#else

enum {
    kAUSamplerProperty_LoadPresetFromBank = 4100,
    kAUSamplerProperty_BankAndPreset = kAUSamplerProperty_LoadPresetFromBank
};
#endif

#ifdef __cplusplus
}
#endif
