#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <Availability.h>
#include <CoreAudioTypes/CoreAudioTypes.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioComponentFlags : UInt32;
typedef enum AudioComponentFlags AudioComponentFlags;

enum AudioComponentFlags : UInt32 {
    kAudioComponentFlag_Unsearchable API_AVAILABLE(macos(10.7)) = 1,
    kAudioComponentFlag_SandboxSafe API_AVAILABLE(macos(10.8)) = 2,
    kAudioComponentFlag_IsV3AudioUnit API_AVAILABLE(macos(10.11)) = 4,
    kAudioComponentFlag_RequiresAsyncInstantiation API_AVAILABLE(macos(10.11)) = 8,
    kAudioComponentFlag_CanLoadInProcess API_AVAILABLE(macos(10.11)) = 16
};
#else
typedef UInt32 AudioComponentFlags;

enum {
    kAudioComponentFlag_Unsearchable API_AVAILABLE(macos(10.7)) = 1,
    kAudioComponentFlag_SandboxSafe API_AVAILABLE(macos(10.8)) = 2,
    kAudioComponentFlag_IsV3AudioUnit API_AVAILABLE(macos(10.11)) = 4,
    kAudioComponentFlag_RequiresAsyncInstantiation API_AVAILABLE(macos(10.11)) = 8,
    kAudioComponentFlag_CanLoadInProcess API_AVAILABLE(macos(10.11)) = 16
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AudioComponentInstantiationOptions : UInt32;
typedef enum AudioComponentInstantiationOptions AudioComponentInstantiationOptions;

enum AudioComponentInstantiationOptions : UInt32 {
    kAudioComponentInstantiation_LoadOutOfProcess API_AVAILABLE(macos(10.11)) = 1,
    kAudioComponentInstantiation_LoadInProcess API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios) = 2,
    kAudioComponentInstantiation_LoadedRemotely API_UNAVAILABLE(macos) = 1U << 31
};
#else
typedef UInt32 AudioComponentInstantiationOptions;

enum {
    kAudioComponentInstantiation_LoadOutOfProcess API_AVAILABLE(macos(10.11)) = 1,
    kAudioComponentInstantiation_LoadInProcess API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios) = 2,
    kAudioComponentInstantiation_LoadedRemotely API_UNAVAILABLE(macos) = 1U << 31
};
#endif

struct AudioComponentDescription {
    OSType componentType;
    OSType componentSubType;
    OSType componentManufacturer;
    UInt32 componentFlags;
    UInt32 componentFlagsMask;
};
typedef struct AudioComponentDescription AudioComponentDescription;
struct OpaqueAudioComponent;
typedef struct OpaqueAudioComponent *AudioComponent;
struct ComponentInstanceRecord;
typedef struct ComponentInstanceRecord *AudioComponentInstance;
typedef OSStatus (*AudioComponentMethod)(void * _Nonnull, ...);

struct AudioComponentPlugInInterface {
    OSStatus (* _Nonnull Open)(void * _Nonnull, AudioComponentInstance _Nonnull);
    OSStatus (* _Nonnull Close)(void * _Nonnull);
    AudioComponentMethod _Nullable (* _Nonnull Lookup)(SInt16);
    void * _Nullable reserved;
};
typedef struct AudioComponentPlugInInterface AudioComponentPlugInInterface;
typedef AudioComponentPlugInInterface * _Nullable (*AudioComponentFactoryFunction)(const AudioComponentDescription * _Nonnull);
extern AudioComponent _Nullable AudioComponentFindNext(AudioComponent _Nullable inComponent, const AudioComponentDescription * _Nonnull inDesc) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern UInt32 AudioComponentCount(const AudioComponentDescription * _Nonnull inDesc) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioComponentCopyName(AudioComponent _Nonnull inComponent, CFStringRef _Nullable * _Nonnull outName) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioComponentGetDescription(AudioComponent _Nonnull inComponent, AudioComponentDescription * _Nonnull outDesc) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioComponentGetVersion(AudioComponent _Nonnull inComponent, UInt32 * _Nonnull outVersion) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__
@class NSImage;
extern NSImage * _Nullable AudioComponentGetIcon(AudioComponent _Nonnull comp) API_DEPRECATED("No longer supported.", macos(10.11, 11.0)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
extern OSStatus AudioComponentInstanceNew(AudioComponent _Nonnull inComponent, AudioComponentInstance _Nullable * _Nonnull outInstance) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern void AudioComponentInstantiate(AudioComponent _Nonnull inComponent, AudioComponentInstantiationOptions inOptions, void (^ _Nonnull inCompletionHandler)(AudioComponentInstance _Nullable, OSStatus)) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioComponentInstanceDispose(AudioComponentInstance _Nonnull inInstance) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern AudioComponent _Nonnull AudioComponentInstanceGetComponent(AudioComponentInstance _Nonnull inInstance) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
extern Boolean AudioComponentInstanceCanDo(AudioComponentInstance _Nonnull inInstance, SInt16 inSelectorID) API_AVAILABLE(macos(10.6), ios(3.0), watchos(2.0), tvos(9.0));
extern AudioComponent _Nonnull AudioComponentRegister(const AudioComponentDescription * _Nonnull inDesc, CFStringRef _Nonnull inName, UInt32 inVersion, AudioComponentFactoryFunction _Nonnull inFactory) API_AVAILABLE(macos(10.7), ios(5.0), watchos(2.0), tvos(9.0));
extern OSStatus AudioComponentCopyConfigurationInfo(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable * _Nonnull outConfigurationInfo) API_AVAILABLE(macos(10.7), ios(16.0)) API_UNAVAILABLE(watchos, tvos);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioComponentValidationResult : UInt32;
typedef enum AudioComponentValidationResult AudioComponentValidationResult;

enum AudioComponentValidationResult : UInt32 {
    kAudioComponentValidationResult_Unknown = 0,
    kAudioComponentValidationResult_Passed,
    kAudioComponentValidationResult_Failed,
    kAudioComponentValidationResult_TimedOut,
    kAudioComponentValidationResult_UnauthorizedError_Open,
    kAudioComponentValidationResult_UnauthorizedError_Init
};
#else
typedef UInt32 AudioComponentValidationResult;

enum {
    kAudioComponentValidationResult_Unknown = 0,
    kAudioComponentValidationResult_Passed,
    kAudioComponentValidationResult_Failed,
    kAudioComponentValidationResult_TimedOut,
    kAudioComponentValidationResult_UnauthorizedError_Open,
    kAudioComponentValidationResult_UnauthorizedError_Init
};
#endif

#define kAudioComponentConfigurationInfo_ValidationResult "ValidationResult"

extern OSStatus AudioComponentValidate(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable inValidationParameters, AudioComponentValidationResult * _Nonnull outValidationResult) API_AVAILABLE(macos(10.7), ios(16.0)) API_UNAVAILABLE(watchos, tvos);
extern OSStatus AudioComponentValidateWithResults(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable inValidationParameters, void (^ _Nonnull inCompletionHandler)(AudioComponentValidationResult, CFDictionaryRef _Nonnull)) API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos);

#define kAudioComponentValidationParameter_TimeOut "TimeOut"
#define kAudioComponentValidationParameter_ForceValidation "ForceValidation"
#define kAudioComponentValidationParameter_LoadOutOfProcess "LoadOutOfProcess"

#ifdef __cplusplus
}
#endif
