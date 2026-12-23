#pragma once
#include <os/availability.h>
#include <AudioToolbox/AudioComponent.h>

#define AU_SUPPORT_INTERAPP_AUDIO 1

typedef AudioComponentInstance AudioUnit;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// A unit at the end of a chain, which plays, records, or is rendered by the program.
    kAudioUnitType_Output = 'auou',
    /// An instrument that makes sound from notes.
    kAudioUnitType_MusicDevice = 'aumu',
    /// An effect that also understands notes and controllers.
    kAudioUnitType_MusicEffect = 'aumf',
    /// A unit that changes how sound is written down, not how it sounds.
    kAudioUnitType_FormatConverter = 'aufc',
    kAudioUnitType_Effect = 'aufx',
    /// A unit that puts several sounds together.
    kAudioUnitType_Mixer = 'aumx',
    kAudioUnitType_Panner = 'aupn',
    kAudioUnitType_Generator = 'augn',
    kAudioUnitType_OfflineEffect = 'auol',
    kAudioUnitType_MIDIProcessor = 'aumi',
    kAudioUnitType_SpeechSynthesizer API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0)) = 'ausp',
    kAudioUnitType_HeadTrackingBinauralRenderer API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = 'auht'
};
#else

enum {
    /// A unit at the end of a chain, which plays, records, or is rendered by the program.
    kAudioUnitType_Output = 'auou',
    /// An instrument that makes sound from notes.
    kAudioUnitType_MusicDevice = 'aumu',
    /// An effect that also understands notes and controllers.
    kAudioUnitType_MusicEffect = 'aumf',
    /// A unit that changes how sound is written down, not how it sounds.
    kAudioUnitType_FormatConverter = 'aufc',
    kAudioUnitType_Effect = 'aufx',
    /// A unit that puts several sounds together.
    kAudioUnitType_Mixer = 'aumx',
    kAudioUnitType_Panner = 'aupn',
    kAudioUnitType_Generator = 'augn',
    kAudioUnitType_OfflineEffect = 'auol',
    kAudioUnitType_MIDIProcessor = 'aumi',
    kAudioUnitType_SpeechSynthesizer API_AVAILABLE(ios(16.0), macos(13.0), watchos(9.0), tvos(16.0)) = 'ausp',
    kAudioUnitType_HeadTrackingBinauralRenderer API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = 'auht'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitType_RemoteEffect = 'aurx',
    kAudioUnitType_RemoteGenerator = 'aurg',
    kAudioUnitType_RemoteInstrument = 'auri',
    kAudioUnitType_RemoteMusicEffect = 'aurm'
};
#else

enum {
    kAudioUnitType_RemoteEffect = 'aurx',
    kAudioUnitType_RemoteGenerator = 'aurg',
    kAudioUnitType_RemoteInstrument = 'auri',
    kAudioUnitType_RemoteMusicEffect = 'aurm'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// The maker of the units that are always there.
    kAudioUnitManufacturer_Apple = 'appl'
};
#else

enum {
    /// The maker of the units that are always there.
    kAudioUnitManufacturer_Apple = 'appl'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// An output without a device: it makes sound when the program renders it.
    kAudioUnitSubType_GenericOutput = 'genr',
    /// An output and input meant for speech. Here it does nothing to the voice.
    kAudioUnitSubType_VoiceProcessingIO = 'vpio'
};
#else

enum {
    /// An output without a device: it makes sound when the program renders it.
    kAudioUnitSubType_GenericOutput = 'genr',
    /// An output and input meant for speech. Here it does nothing to the voice.
    kAudioUnitSubType_VoiceProcessingIO = 'vpio'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// An output and input over a device that the program chooses.
    kAudioUnitSubType_HALOutput = 'ahal',
    /// An output over the device that sound usually goes to.
    kAudioUnitSubType_DefaultOutput = 'def ',
    /// An output over the device for alerts.
    kAudioUnitSubType_SystemOutput = 'sys '
};
#else

enum {
    /// An output and input over a device that the program chooses.
    kAudioUnitSubType_HALOutput = 'ahal',
    /// An output over the device that sound usually goes to.
    kAudioUnitSubType_DefaultOutput = 'def ',
    /// An output over the device for alerts.
    kAudioUnitSubType_SystemOutput = 'sys '
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// The instrument for sound banks. Here every note is a plain tone.
    kAudioUnitSubType_DLSSynth = 'dls ',
    kAudioUnitSubType_Sampler = 'samp',
    kAudioUnitSubType_MIDISynth = 'msyn'
};
#else

enum {
    /// The instrument for sound banks. Here every note is a plain tone.
    kAudioUnitSubType_DLSSynth = 'dls ',
    kAudioUnitSubType_Sampler = 'samp',
    kAudioUnitSubType_MIDISynth = 'msyn'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// Changes the format and the sample rate.
    kAudioUnitSubType_AUConverter = 'conv',
    /// Plays faster or slower, which makes the sound higher or lower too.
    kAudioUnitSubType_Varispeed = 'vari',
    kAudioUnitSubType_DeferredRenderer = 'defr',
    kAudioUnitSubType_Splitter = 'splt',
    kAudioUnitSubType_MultiSplitter = 'mspl',
    kAudioUnitSubType_Merger = 'merg',
    kAudioUnitSubType_NewTimePitch = 'nutp',
    kAudioUnitSubType_AUiPodTimeOther = 'ipto',
    kAudioUnitSubType_RoundTripAAC = 'raac',
    kAudioUnitSubType_AUAudioMix API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) = 'amix'
};
#else

enum {
    /// Changes the format and the sample rate.
    kAudioUnitSubType_AUConverter = 'conv',
    /// Plays faster or slower, which makes the sound higher or lower too.
    kAudioUnitSubType_Varispeed = 'vari',
    kAudioUnitSubType_DeferredRenderer = 'defr',
    kAudioUnitSubType_Splitter = 'splt',
    kAudioUnitSubType_MultiSplitter = 'mspl',
    kAudioUnitSubType_Merger = 'merg',
    kAudioUnitSubType_NewTimePitch = 'nutp',
    kAudioUnitSubType_AUiPodTimeOther = 'ipto',
    kAudioUnitSubType_RoundTripAAC = 'raac',
    kAudioUnitSubType_AUAudioMix API_AVAILABLE(macos(26.0), ios(26.0)) API_UNAVAILABLE(watchos, tvos, visionos) = 'amix'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSubType_TimePitch = 'tmpt'
};
#else

enum {
    kAudioUnitSubType_TimePitch = 'tmpt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSubType_PeakLimiter = 'lmtr',
    kAudioUnitSubType_DynamicsProcessor = 'dcmp',
    kAudioUnitSubType_LowPassFilter = 'lpas',
    kAudioUnitSubType_HighPassFilter = 'hpas',
    kAudioUnitSubType_BandPassFilter = 'bpas',
    kAudioUnitSubType_HighShelfFilter = 'hshf',
    kAudioUnitSubType_LowShelfFilter = 'lshf',
    kAudioUnitSubType_ParametricEQ = 'pmeq',
    kAudioUnitSubType_Distortion = 'dist',
    kAudioUnitSubType_Delay = 'dely',
    kAudioUnitSubType_SampleDelay = 'sdly',
    kAudioUnitSubType_NBandEQ = 'nbeq',
    kAudioUnitSubType_Reverb2 = 'rvb2',
    kAudioUnitSubType_AUSoundIsolation API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) = 'vois'
};
#else

enum {
    kAudioUnitSubType_PeakLimiter = 'lmtr',
    kAudioUnitSubType_DynamicsProcessor = 'dcmp',
    kAudioUnitSubType_LowPassFilter = 'lpas',
    kAudioUnitSubType_HighPassFilter = 'hpas',
    kAudioUnitSubType_BandPassFilter = 'bpas',
    kAudioUnitSubType_HighShelfFilter = 'hshf',
    kAudioUnitSubType_LowShelfFilter = 'lshf',
    kAudioUnitSubType_ParametricEQ = 'pmeq',
    kAudioUnitSubType_Distortion = 'dist',
    kAudioUnitSubType_Delay = 'dely',
    kAudioUnitSubType_SampleDelay = 'sdly',
    kAudioUnitSubType_NBandEQ = 'nbeq',
    kAudioUnitSubType_Reverb2 = 'rvb2',
    kAudioUnitSubType_AUSoundIsolation API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(tvos, watchos) = 'vois'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSubType_GraphicEQ = 'greq',
    kAudioUnitSubType_MultiBandCompressor = 'mcmp',
    kAudioUnitSubType_MatrixReverb = 'mrev',
    kAudioUnitSubType_Pitch = 'tmpt',
    kAudioUnitSubType_AUFilter = 'filt',
    kAudioUnitSubType_NetSend = 'nsnd',
    kAudioUnitSubType_RogerBeep = 'rogr'
};
#else

enum {
    kAudioUnitSubType_GraphicEQ = 'greq',
    kAudioUnitSubType_MultiBandCompressor = 'mcmp',
    kAudioUnitSubType_MatrixReverb = 'mrev',
    kAudioUnitSubType_Pitch = 'tmpt',
    kAudioUnitSubType_AUFilter = 'filt',
    kAudioUnitSubType_NetSend = 'nsnd',
    kAudioUnitSubType_RogerBeep = 'rogr'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// A mixer with a volume and a side for each input.
    kAudioUnitSubType_MultiChannelMixer = 'mcmx',
    /// A mixer with a volume for each way from a channel that comes in to one that goes out.
    kAudioUnitSubType_MatrixMixer = 'mxmx',
    /// A mixer that puts each input at a place around the listener.
    kAudioUnitSubType_SpatialMixer = '3dem'
};
#else

enum {
    /// A mixer with a volume and a side for each input.
    kAudioUnitSubType_MultiChannelMixer = 'mcmx',
    /// A mixer with a volume for each way from a channel that comes in to one that goes out.
    kAudioUnitSubType_MatrixMixer = 'mxmx',
    /// A mixer that puts each input at a place around the listener.
    kAudioUnitSubType_SpatialMixer = '3dem'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    /// A mixer of many inputs into two channels.
    kAudioUnitSubType_StereoMixer = 'smxr',
    kAudioUnitSubType_3DMixer API_DEPRECATED("No longer supported.", macos(10.3, 10.10)) API_UNAVAILABLE(ios, watchos, tvos) = '3dmx'
};
#else

enum {
    /// A mixer of many inputs into two channels.
    kAudioUnitSubType_StereoMixer = 'smxr',
    kAudioUnitSubType_3DMixer API_DEPRECATED("No longer supported.", macos(10.3, 10.10)) API_UNAVAILABLE(ios, watchos, tvos) = '3dmx'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSubType_SphericalHeadPanner = 'sphr',
    kAudioUnitSubType_VectorPanner = 'vbas',
    kAudioUnitSubType_SoundFieldPanner = 'ambi',
    kAudioUnitSubType_HRTFPanner = 'hrtf'
};
#else

enum {
    kAudioUnitSubType_SphericalHeadPanner = 'sphr',
    kAudioUnitSubType_VectorPanner = 'vbas',
    kAudioUnitSubType_SoundFieldPanner = 'ambi',
    kAudioUnitSubType_HRTFPanner = 'hrtf'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitSubType_NetReceive = 'nrcv',
    kAudioUnitSubType_ScheduledSoundPlayer = 'sspl',
    kAudioUnitSubType_AudioFilePlayer = 'afpl'
};
#else

enum {
    kAudioUnitSubType_NetReceive = 'nrcv',
    kAudioUnitSubType_ScheduledSoundPlayer = 'sspl',
    kAudioUnitSubType_AudioFilePlayer = 'afpl'
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioUnitRenderActionFlags : UInt32;
typedef enum AudioUnitRenderActionFlags AudioUnitRenderActionFlags;

enum AudioUnitRenderActionFlags : UInt32 {
    kAudioUnitRenderAction_PreRender = (1UL << 2),
    kAudioUnitRenderAction_PostRender = (1UL << 3),
    kAudioUnitRenderAction_OutputIsSilence = (1UL << 4),
    kAudioOfflineUnitRenderAction_Preflight = (1UL << 5),
    kAudioOfflineUnitRenderAction_Render = (1UL << 6),
    kAudioOfflineUnitRenderAction_Complete = (1UL << 7),
    kAudioUnitRenderAction_PostRenderError = (1UL << 8),
    kAudioUnitRenderAction_DoNotCheckRenderArgs = (1UL << 9)
};
#else
typedef UInt32 AudioUnitRenderActionFlags;

enum {
    kAudioUnitRenderAction_PreRender = (1UL << 2),
    kAudioUnitRenderAction_PostRender = (1UL << 3),
    kAudioUnitRenderAction_OutputIsSilence = (1UL << 4),
    kAudioOfflineUnitRenderAction_Preflight = (1UL << 5),
    kAudioOfflineUnitRenderAction_Render = (1UL << 6),
    kAudioOfflineUnitRenderAction_Complete = (1UL << 7),
    kAudioUnitRenderAction_PostRenderError = (1UL << 8),
    kAudioUnitRenderAction_DoNotCheckRenderArgs = (1UL << 9)
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioUnitErr_InvalidProperty = -10879,
    kAudioUnitErr_InvalidParameter = -10878,
    kAudioUnitErr_InvalidElement = -10877,
    kAudioUnitErr_NoConnection = -10876,
    kAudioUnitErr_FailedInitialization = -10875,
    kAudioUnitErr_TooManyFramesToProcess = -10874,
    kAudioUnitErr_InvalidFile = -10871,
    kAudioUnitErr_UnknownFileType = -10870,
    kAudioUnitErr_FileNotSpecified = -10869,
    kAudioUnitErr_FormatNotSupported = -10868,
    kAudioUnitErr_Uninitialized = -10867,
    kAudioUnitErr_InvalidScope = -10866,
    kAudioUnitErr_PropertyNotWritable = -10865,
    kAudioUnitErr_CannotDoInCurrentContext = -10863,
    kAudioUnitErr_InvalidPropertyValue = -10851,
    kAudioUnitErr_PropertyNotInUse = -10850,
    kAudioUnitErr_Initialized = -10849,
    kAudioUnitErr_InvalidOfflineRender = -10848,
    kAudioUnitErr_Unauthorized = -10847,
    kAudioUnitErr_MIDIOutputBufferFull = -66753,
    kAudioComponentErr_InstanceTimedOut = -66754,
    kAudioComponentErr_InstanceInvalidated = -66749,
    kAudioUnitErr_RenderTimeout = -66745,
    kAudioUnitErr_ExtensionNotFound = -66744,
    kAudioUnitErr_InvalidParameterValue = -66743,
    kAudioUnitErr_InvalidFilePath = -66742,
    kAudioUnitErr_MissingKey = -66741,
    kAudioUnitErr_ComponentManagerNotSupported = -66740,
    kAudioUnitErr_MultipleVoiceProcessors = -66635
};
#else

enum {
    kAudioUnitErr_InvalidProperty = -10879,
    kAudioUnitErr_InvalidParameter = -10878,
    kAudioUnitErr_InvalidElement = -10877,
    kAudioUnitErr_NoConnection = -10876,
    kAudioUnitErr_FailedInitialization = -10875,
    kAudioUnitErr_TooManyFramesToProcess = -10874,
    kAudioUnitErr_InvalidFile = -10871,
    kAudioUnitErr_UnknownFileType = -10870,
    kAudioUnitErr_FileNotSpecified = -10869,
    kAudioUnitErr_FormatNotSupported = -10868,
    kAudioUnitErr_Uninitialized = -10867,
    kAudioUnitErr_InvalidScope = -10866,
    kAudioUnitErr_PropertyNotWritable = -10865,
    kAudioUnitErr_CannotDoInCurrentContext = -10863,
    kAudioUnitErr_InvalidPropertyValue = -10851,
    kAudioUnitErr_PropertyNotInUse = -10850,
    kAudioUnitErr_Initialized = -10849,
    kAudioUnitErr_InvalidOfflineRender = -10848,
    kAudioUnitErr_Unauthorized = -10847,
    kAudioUnitErr_MIDIOutputBufferFull = -66753,
    kAudioComponentErr_InstanceTimedOut = -66754,
    kAudioComponentErr_InstanceInvalidated = -66749,
    kAudioUnitErr_RenderTimeout = -66745,
    kAudioUnitErr_ExtensionNotFound = -66744,
    kAudioUnitErr_InvalidParameterValue = -66743,
    kAudioUnitErr_InvalidFilePath = -66742,
    kAudioUnitErr_MissingKey = -66741,
    kAudioUnitErr_ComponentManagerNotSupported = -66740,
    kAudioUnitErr_MultipleVoiceProcessors = -66635
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : OSStatus {
    kAudioComponentErr_DuplicateDescription = -66752,
    kAudioComponentErr_UnsupportedType = -66751,
    kAudioComponentErr_TooManyInstances = -66750,
    kAudioComponentErr_NotPermitted = -66748,
    kAudioComponentErr_InitializationTimedOut = -66747,
    kAudioComponentErr_InvalidFormat = -66746
};
#else

enum {
    kAudioComponentErr_DuplicateDescription = -66752,
    kAudioComponentErr_UnsupportedType = -66751,
    kAudioComponentErr_TooManyInstances = -66750,
    kAudioComponentErr_NotPermitted = -66748,
    kAudioComponentErr_InitializationTimedOut = -66747,
    kAudioComponentErr_InvalidFormat = -66746
};
#endif
typedef UInt32 AudioUnitPropertyID;
typedef UInt32 AudioUnitScope;
typedef UInt32 AudioUnitElement;
typedef UInt32 AudioUnitParameterID;
typedef Float32 AudioUnitParameterValue;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AUParameterEventType : UInt32;
typedef enum AUParameterEventType AUParameterEventType;

enum AUParameterEventType : UInt32 {
    kParameterEvent_Immediate = 1,
    kParameterEvent_Ramped = 2
};
#else
typedef UInt32 AUParameterEventType;

enum {
    kParameterEvent_Immediate = 1,
    kParameterEvent_Ramped = 2
};
#endif

/// A change of a parameter at some frame of the next slice, at once or as a ramp.
struct AudioUnitParameterEvent {
    AudioUnitScope scope;
    AudioUnitElement element;
    AudioUnitParameterID parameter;
    AUParameterEventType eventType;
    union {
        struct {
            SInt32 startBufferOffset;
            UInt32 durationInFrames;
            AudioUnitParameterValue startValue;
            AudioUnitParameterValue endValue;
        } ramp;
        struct {
            UInt32 bufferOffset;
            AudioUnitParameterValue value;
        } immediate;
    } eventValues;
};
typedef struct AudioUnitParameterEvent AudioUnitParameterEvent;

/// Which parameter of which part of a unit.
struct AudioUnitParameter {
    AudioUnit _Nonnull mAudioUnit;
    AudioUnitParameterID mParameterID;
    AudioUnitScope mScope;
    AudioUnitElement mElement;
};
typedef struct AudioUnitParameter AudioUnitParameter;

/// Which property of which part of a unit.
struct AudioUnitProperty {
    AudioUnit _Nonnull mAudioUnit;
    AudioUnitPropertyID mPropertyID;
    AudioUnitScope mScope;
    AudioUnitElement mElement;
};
typedef struct AudioUnitProperty AudioUnitProperty;
/// Gives a unit the sound for one of its inputs, or is told before and after a unit renders.
typedef OSStatus (*AURenderCallback)(void * _Nonnull, AudioUnitRenderActionFlags * _Nonnull, const AudioTimeStamp * _Nonnull, UInt32, UInt32, AudioBufferList * _Nullable) __attribute__((nonblocking));
/// Is told that a property of a unit has changed.
typedef void (*AudioUnitPropertyListenerProc)(void * _Nonnull, AudioUnit _Nonnull, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement);
typedef void (*AUInputSamplesInOutputCallback)(void * _Nonnull, const AudioTimeStamp * _Nonnull, Float64, Float64) __attribute__((nonblocking));
extern const CFStringRef _Nonnull kAudioComponentRegistrationsChangedNotification API_AVAILABLE(macos(10.11), ios(7.0), watchos(2.0), tvos(9.0));
extern const CFStringRef _Nonnull kAudioComponentInstanceInvalidationNotification API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// Gets a unit ready to render with the formats it has now.
extern OSStatus AudioUnitInitialize(AudioUnit _Nonnull inUnit) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Undoes what initializing did, so that formats can change again.
extern OSStatus AudioUnitUninitialize(AudioUnit _Nonnull inUnit) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// How many bytes a property takes, and whether it can be set.
extern OSStatus AudioUnitGetPropertyInfo(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement, UInt32 * _Nullable outDataSize, Boolean * _Nullable outWritable) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Copies the value of a property out.
extern OSStatus AudioUnitGetProperty(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement, void * _Nonnull outData, UInt32 * _Nonnull ioDataSize) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Gives a property a value.
extern OSStatus AudioUnitSetProperty(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitScope inScope, AudioUnitElement inElement, const void * _Nullable inData, UInt32 inDataSize) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Has a function told whenever a property changes.
extern OSStatus AudioUnitAddPropertyListener(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitPropertyListenerProc _Nonnull inProc, void * _Nullable inProcUserData) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Stops telling a function, for one context only.
extern OSStatus AudioUnitRemovePropertyListenerWithUserData(AudioUnit _Nonnull inUnit, AudioUnitPropertyID inID, AudioUnitPropertyListenerProc _Nonnull inProc, void * _Nullable inProcUserData) API_AVAILABLE(macos(10.5), ios(2.0), watchos(2.0), tvos(9.0));
/// Has a function called before and after each slice.
extern OSStatus AudioUnitAddRenderNotify(AudioUnit _Nonnull inUnit, AURenderCallback _Nonnull inProc, void * _Nullable inProcUserData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Stops calling a function around the slices.
extern OSStatus AudioUnitRemoveRenderNotify(AudioUnit _Nonnull inUnit, AURenderCallback _Nonnull inProc, void * _Nullable inProcUserData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// What a parameter is set to.
extern OSStatus AudioUnitGetParameter(AudioUnit _Nonnull inUnit, AudioUnitParameterID inID, AudioUnitScope inScope, AudioUnitElement inElement, AudioUnitParameterValue * _Nonnull outValue) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Sets a parameter, from the next slice on.
extern OSStatus AudioUnitSetParameter(AudioUnit _Nonnull inUnit, AudioUnitParameterID inID, AudioUnitScope inScope, AudioUnitElement inElement, AudioUnitParameterValue inValue, UInt32 inBufferOffsetInFrames) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
/// Changes parameters at certain frames of the next slice.
extern OSStatus AudioUnitScheduleParameters(AudioUnit _Nonnull inUnit, const AudioUnitParameterEvent * _Nonnull inParameterEvent, UInt32 inNumParamEvents) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes a slice of sound at one output, drawing on whatever the inputs are connected to.
extern OSStatus AudioUnitRender(AudioUnit _Nonnull inUnit, AudioUnitRenderActionFlags * _Nullable ioActionFlags, const AudioTimeStamp * _Nonnull inTimeStamp, UInt32 inOutputBusNumber, UInt32 inNumberFrames, AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.2), ios(2.0), watchos(2.0), tvos(9.0));
/// Runs sound through a unit in place, without its connections.
extern OSStatus AudioUnitProcess(AudioUnit _Nonnull inUnit, AudioUnitRenderActionFlags * _Nullable ioActionFlags, const AudioTimeStamp * _Nonnull inTimeStamp, UInt32 inNumberFrames, AudioBufferList * _Nonnull ioData) API_AVAILABLE(macos(10.7), ios(6.0), watchos(2.0), tvos(9.0));
/// Runs several sounds through a unit at once, without its connections.
extern OSStatus AudioUnitProcessMultiple(AudioUnit _Nonnull inUnit, AudioUnitRenderActionFlags * _Nullable ioActionFlags, const AudioTimeStamp * _Nonnull inTimeStamp, UInt32 inNumberFrames, UInt32 inNumberInputBufferLists, const AudioBufferList * _Nonnull * _Nonnull inInputBufferLists, UInt32 inNumberOutputBufferLists, AudioBufferList * _Nonnull * _Nonnull ioOutputBufferLists) API_AVAILABLE(macos(10.7), ios(6.0), watchos(2.0), tvos(9.0));
/// Forgets the sound that is still under way in a unit, but none of its settings.
extern OSStatus AudioUnitReset(AudioUnit _Nonnull inUnit, AudioUnitScope inScope, AudioUnitElement inElement) API_AVAILABLE(macos(10.0), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioOutputUnitPublish(const AudioComponentDescription * _Nonnull inDesc, CFStringRef _Nonnull inName, UInt32 inVersion, AudioUnit _Nonnull inOutputUnit) API_DEPRECATED("No longer supported.", ios(7.0, 13.0), watchos(2.0, 6.0), tvos(9.0, 13.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos);
extern CFAbsoluteTime AudioComponentGetLastActiveTime(AudioComponent _Nonnull comp) API_DEPRECATED("No longer supported.", ios(7.0, 13.0), watchos(2.0, 6.0), tvos(9.0, 13.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(macos);
#ifdef __OBJC__
@class NSImage;
extern NSImage * _Nullable AudioComponentCopyIcon(AudioComponent _Nonnull comp) API_AVAILABLE(macos(11.0)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
extern OSStatus AudioUnitExtensionSetComponentList(CFStringRef _Nonnull extensionIdentifier, CFArrayRef _Nullable audioComponentInfo) API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(tvos, watchos);
extern CFArrayRef _Nullable AudioUnitExtensionCopyComponentList(CFStringRef _Nonnull extensionIdentifier) API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(tvos, watchos);

enum {
    kAudioUnitRange = 0,
    kAudioUnitInitializeSelect = 1,
    kAudioUnitUninitializeSelect = 2,
    kAudioUnitGetPropertyInfoSelect = 3,
    kAudioUnitGetPropertySelect = 4,
    kAudioUnitSetPropertySelect = 5,
    kAudioUnitAddPropertyListenerSelect = 10,
    kAudioUnitRemovePropertyListenerSelect = 11,
    kAudioUnitRemovePropertyListenerWithUserDataSelect = 18,
    kAudioUnitAddRenderNotifySelect = 15,
    kAudioUnitRemoveRenderNotifySelect = 16,
    kAudioUnitGetParameterSelect = 6,
    kAudioUnitSetParameterSelect = 7,
    kAudioUnitScheduleParametersSelect = 17,
    kAudioUnitRenderSelect = 14,
    kAudioUnitResetSelect = 9,
    kAudioUnitComplexRenderSelect = 19,
    kAudioUnitProcessSelect = 20,
    kAudioUnitProcessMultipleSelect = 21
};
typedef OSStatus (*AudioUnitInitializeProc)(void * _Nonnull);
typedef OSStatus (*AudioUnitUninitializeProc)(void * _Nonnull);
typedef OSStatus (*AudioUnitGetPropertyInfoProc)(void * _Nonnull, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement, UInt32 * _Nullable, Boolean * _Nullable);
typedef OSStatus (*AudioUnitGetPropertyProc)(void * _Nonnull, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement, void * _Nonnull, UInt32 * _Nonnull);
typedef OSStatus (*AudioUnitSetPropertyProc)(void * _Nonnull, AudioUnitPropertyID, AudioUnitScope, AudioUnitElement, const void * _Nonnull, UInt32);
typedef OSStatus (*AudioUnitAddPropertyListenerProc)(void * _Nonnull, AudioUnitPropertyID, AudioUnitPropertyListenerProc _Nonnull, void * _Nonnull);
typedef OSStatus (*AudioUnitRemovePropertyListenerProc)(void * _Nonnull, AudioUnitPropertyID, AudioUnitPropertyListenerProc _Nonnull);
typedef OSStatus (*AudioUnitRemovePropertyListenerWithUserDataProc)(void * _Nonnull, AudioUnitPropertyID, AudioUnitPropertyListenerProc _Nonnull, void * _Nullable);
typedef OSStatus (*AudioUnitAddRenderNotifyProc)(void * _Nonnull, AURenderCallback _Nonnull, void * _Nullable);
typedef OSStatus (*AudioUnitRemoveRenderNotifyProc)(void * _Nonnull, AURenderCallback _Nonnull, void * _Nullable);
typedef OSStatus (*AudioUnitScheduleParametersProc)(void * _Nonnull, const AudioUnitParameterEvent * _Nonnull, UInt32) __attribute__((nonblocking));
typedef OSStatus (*AudioUnitResetProc)(void * _Nonnull, AudioUnitScope, AudioUnitElement);
typedef OSStatus (*AudioUnitComplexRenderProc)(void * _Nonnull, AudioUnitRenderActionFlags * _Nullable, const AudioTimeStamp * _Nonnull, UInt32, UInt32, UInt32 * _Nonnull, AudioStreamPacketDescription * _Nonnull, AudioBufferList * _Nonnull, void * _Nonnull, UInt32 * _Nonnull) __attribute__((nonblocking));
typedef OSStatus (*AudioUnitProcessProc)(void * _Nonnull, AudioUnitRenderActionFlags * _Nullable, const AudioTimeStamp * _Nonnull, UInt32, AudioBufferList * _Nonnull) __attribute__((nonblocking));
typedef OSStatus (*AudioUnitProcessMultipleProc)(void * _Nonnull, AudioUnitRenderActionFlags * _Nullable, const AudioTimeStamp * _Nonnull, UInt32, UInt32, const AudioBufferList * _Nonnull * _Nonnull, UInt32, AudioBufferList * _Nonnull * _Nonnull) __attribute__((nonblocking));
typedef OSStatus (*AudioUnitGetParameterProc)(void * _Nonnull, AudioUnitParameterID, AudioUnitScope, AudioUnitElement, AudioUnitParameterValue * _Nonnull) __attribute__((nonblocking));
typedef OSStatus (*AudioUnitSetParameterProc)(void * _Nonnull, AudioUnitParameterID, AudioUnitScope, AudioUnitElement, AudioUnitParameterValue, UInt32) __attribute__((nonblocking));
typedef OSStatus (*AudioUnitRenderProc)(void * _Nonnull, AudioUnitRenderActionFlags * _Nullable, const AudioTimeStamp * _Nonnull, UInt32, UInt32, AudioBufferList * _Nonnull) __attribute__((nonblocking));
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) __attribute__((deprecated("No longer supported."))) : OSStatus {
    kAudioUnitErr_IllegalInstrument = -10873,
    kAudioUnitErr_InstrumentTypeNotFound = -10872
};
#else

enum __attribute__((deprecated("No longer supported."))) {
    kAudioUnitErr_IllegalInstrument = -10873,
    kAudioUnitErr_InstrumentTypeNotFound = -10872
};
#endif

#ifdef __cplusplus
}
#endif
