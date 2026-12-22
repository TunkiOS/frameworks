#pragma once
#include <os/availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <CoreAudio/AudioHardwareBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreFoundation/CFPlugInCOM.h>

#ifdef __cplusplus
extern "C" {
#endif

struct AudioServerPlugInHostInterface;
typedef struct AudioServerPlugInHostInterface AudioServerPlugInHostInterface;
typedef const AudioServerPlugInHostInterface *AudioServerPlugInHostRef;
struct AudioServerPlugInDriverInterface;
typedef struct AudioServerPlugInDriverInterface AudioServerPlugInDriverInterface;
typedef AudioServerPlugInDriverInterface * _Nullable __autoreleasing *AudioServerPlugInDriverRef;

struct AudioServerPlugInCustomPropertyInfo {
    AudioObjectPropertySelector mSelector;
    UInt32 mPropertyDataType;
    UInt32 mQualifierDataType;
};
typedef struct AudioServerPlugInCustomPropertyInfo AudioServerPlugInCustomPropertyInfo;

struct AudioServerPlugInClientInfo {
    UInt32 mClientID;
    pid_t mProcessID;
    Boolean mIsNativeEndian;
    CFStringRef _Nullable mBundleID;
};
typedef struct AudioServerPlugInClientInfo AudioServerPlugInClientInfo;

struct AudioServerPlugInIOCycleInfo {
    UInt64 mIOCycleCounter;
    UInt32 mNominalIOBufferFrameSize;
    AudioTimeStamp mCurrentTime;
    AudioTimeStamp mInputTime;
    AudioTimeStamp mOutputTime;
    Float64 mMainHostTicksPerFrame;
    Float64 mDeviceHostTicksPerFrame;
};
typedef struct AudioServerPlugInIOCycleInfo AudioServerPlugInIOCycleInfo;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    kAudioObjectPlugInObject = 1
};
#else

enum {
    kAudioObjectPlugInObject = 1
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectID {
    kAudioServerPlugInHostClientID = 0
};
#else

enum {
    kAudioServerPlugInHostClientID = 0
};
#endif
typedef UInt32 AudioServerPlugInCustomPropertyDataType;
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioServerPlugInCustomPropertyDataType {
    kAudioServerPlugInCustomPropertyDataTypeNone = 0,
    kAudioServerPlugInCustomPropertyDataTypeCFString = 'cfst',
    kAudioServerPlugInCustomPropertyDataTypeCFPropertyList = 'plst'
};
#else

enum {
    kAudioServerPlugInCustomPropertyDataTypeNone = 0,
    kAudioServerPlugInCustomPropertyDataTypeCFString = 'cfst',
    kAudioServerPlugInCustomPropertyDataTypeCFPropertyList = 'plst'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioServerPlugInIOOperation : UInt32;
typedef enum AudioServerPlugInIOOperation AudioServerPlugInIOOperation;

enum AudioServerPlugInIOOperation : UInt32 {
    kAudioServerPlugInIOOperationThread = 'thrd',
    kAudioServerPlugInIOOperationCycle = 'cycl',
    kAudioServerPlugInIOOperationReadInput = 'read',
    kAudioServerPlugInIOOperationConvertInput = 'cinp',
    kAudioServerPlugInIOOperationProcessInput = 'pinp',
    kAudioServerPlugInIOOperationProcessOutput = 'pout',
    kAudioServerPlugInIOOperationMixOutput = 'mixo',
    kAudioServerPlugInIOOperationProcessMix = 'pmix',
    kAudioServerPlugInIOOperationConvertMix = 'cmix',
    kAudioServerPlugInIOOperationWriteMix = 'rite'
};
#else
typedef UInt32 AudioServerPlugInIOOperation;

enum {
    kAudioServerPlugInIOOperationThread = 'thrd',
    kAudioServerPlugInIOOperationCycle = 'cycl',
    kAudioServerPlugInIOOperationReadInput = 'read',
    kAudioServerPlugInIOOperationConvertInput = 'cinp',
    kAudioServerPlugInIOOperationProcessInput = 'pinp',
    kAudioServerPlugInIOOperationProcessOutput = 'pout',
    kAudioServerPlugInIOOperationMixOutput = 'mixo',
    kAudioServerPlugInIOOperationProcessMix = 'pmix',
    kAudioServerPlugInIOOperationConvertMix = 'cmix',
    kAudioServerPlugInIOOperationWriteMix = 'rite'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioObjectPropertyCustomPropertyInfoList = 'cust'
};
#else

enum {
    kAudioObjectPropertyCustomPropertyInfoList = 'cust'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioPlugInPropertyResourceBundle = 'rsrc'
};
#else

enum {
    kAudioPlugInPropertyResourceBundle = 'rsrc'
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioDeviceClockAlgorithmSelector : UInt32;
typedef enum AudioDeviceClockAlgorithmSelector AudioDeviceClockAlgorithmSelector;

enum AudioDeviceClockAlgorithmSelector : UInt32 {
    kAudioDeviceClockAlgorithmRaw = 'raww',
    kAudioDeviceClockAlgorithmSimpleIIR = 'iirf',
    kAudioDeviceClockAlgorithm12PtMovingWindowAverage = 'mavg'
};
#else
typedef UInt32 AudioDeviceClockAlgorithmSelector;

enum {
    kAudioDeviceClockAlgorithmRaw = 'raww',
    kAudioDeviceClockAlgorithmSimpleIIR = 'iirf',
    kAudioDeviceClockAlgorithm12PtMovingWindowAverage = 'mavg'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioObjectPropertySelector {
    kAudioDevicePropertyZeroTimeStampPeriod = 'ring',
    kAudioDevicePropertyClockAlgorithm = 'clok',
    kAudioDevicePropertyClockIsStable = 'cstb'
};
#else

enum {
    kAudioDevicePropertyZeroTimeStampPeriod = 'ring',
    kAudioDevicePropertyClockAlgorithm = 'clok',
    kAudioDevicePropertyClockIsStable = 'cstb'
};
#endif

struct AudioServerPlugInHostInterface {
    OSStatus (* _Nonnull PropertiesChanged)(AudioServerPlugInHostRef _Nonnull, AudioObjectID, UInt32, const AudioObjectPropertyAddress * _Nonnull);
    OSStatus (* _Nonnull CopyFromStorage)(AudioServerPlugInHostRef _Nonnull, CFStringRef _Nonnull, CFPropertyListRef _Nullable * _Nonnull);
    OSStatus (* _Nonnull WriteToStorage)(AudioServerPlugInHostRef _Nonnull, CFStringRef _Nonnull, CFPropertyListRef _Nonnull);
    OSStatus (* _Nonnull DeleteFromStorage)(AudioServerPlugInHostRef _Nonnull, CFStringRef _Nonnull);
    OSStatus (* _Nonnull RequestDeviceConfigurationChange)(AudioServerPlugInHostRef _Nonnull, AudioObjectID, UInt64, void * _Nullable);
};

struct AudioServerPlugInDriverInterface {
    void * _Nullable _reserved;
    HRESULT (* _Nonnull QueryInterface)(void * _Nullable, REFIID, LPVOID _Nullable * _Nullable);
    ULONG (* _Nonnull AddRef)(void * _Nullable);
    ULONG (* _Nonnull Release)(void * _Nullable);
    OSStatus (* _Nonnull Initialize)(AudioServerPlugInDriverRef _Nonnull, AudioServerPlugInHostRef _Nonnull);
    OSStatus (* _Nonnull CreateDevice)(AudioServerPlugInDriverRef _Nonnull, CFDictionaryRef _Nonnull, const AudioServerPlugInClientInfo * _Nonnull, AudioObjectID * _Nonnull);
    OSStatus (* _Nonnull DestroyDevice)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID);
    OSStatus (* _Nonnull AddDeviceClient)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, const AudioServerPlugInClientInfo * _Nonnull);
    OSStatus (* _Nonnull RemoveDeviceClient)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, const AudioServerPlugInClientInfo * _Nonnull);
    OSStatus (* _Nonnull PerformDeviceConfigurationChange)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt64, void * _Nullable);
    OSStatus (* _Nonnull AbortDeviceConfigurationChange)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt64, void * _Nullable);
    Boolean (* _Nonnull HasProperty)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, pid_t, const AudioObjectPropertyAddress * _Nonnull);
    OSStatus (* _Nonnull IsPropertySettable)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, pid_t, const AudioObjectPropertyAddress * _Nonnull, Boolean * _Nonnull);
    OSStatus (* _Nonnull GetPropertyDataSize)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, pid_t, const AudioObjectPropertyAddress * _Nonnull, UInt32, const void * _Nullable, UInt32 * _Nonnull);
    OSStatus (* _Nonnull GetPropertyData)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, pid_t, const AudioObjectPropertyAddress * _Nonnull, UInt32, const void * _Nullable, UInt32, UInt32 * _Nonnull, void * _Nonnull);
    OSStatus (* _Nonnull SetPropertyData)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, pid_t, const AudioObjectPropertyAddress * _Nonnull, UInt32, const void * _Nullable, UInt32, const void * _Nonnull);
    OSStatus (* _Nonnull StartIO)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt32);
    OSStatus (* _Nonnull StopIO)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt32);
    OSStatus (* _Nonnull GetZeroTimeStamp)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt32, Float64 * _Nonnull, UInt64 * _Nonnull, UInt64 * _Nonnull) __attribute__((nonblocking));
    OSStatus (* _Nonnull WillDoIOOperation)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt32, UInt32, Boolean * _Nonnull, Boolean * _Nonnull);
    OSStatus (* _Nonnull BeginIOOperation)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt32, UInt32, UInt32, const AudioServerPlugInIOCycleInfo * _Nonnull) __attribute__((nonblocking));
    OSStatus (* _Nonnull DoIOOperation)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, AudioObjectID, UInt32, UInt32, UInt32, const AudioServerPlugInIOCycleInfo * _Nonnull, void * _Nullable, void * _Nullable) __attribute__((nonblocking));
    OSStatus (* _Nonnull EndIOOperation)(AudioServerPlugInDriverRef _Nonnull, AudioObjectID, UInt32, UInt32, UInt32, const AudioServerPlugInIOCycleInfo * _Nonnull) __attribute__((nonblocking));
};
extern OSStatus AudioServerPlugInRegisterMediaDeviceExtension(AudioServerPlugInDriverRef _Nullable inPlugIn, void (^ _Nullable interruptionHandler)()) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos);

#ifdef __cplusplus
}
#endif
