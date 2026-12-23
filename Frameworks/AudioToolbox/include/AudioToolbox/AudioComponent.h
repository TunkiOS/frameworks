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

/// What kind of component is meant. A zero stands for any when one is looked for.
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
/// One of the functions of a plug-in, found by its number.
typedef OSStatus (*AudioComponentMethod)(void * _Nonnull, ...);

/// What a plug-in gives: how it is opened and closed, and where its functions are.
struct AudioComponentPlugInInterface {
    OSStatus (* _Nonnull Open)(void * _Nonnull, AudioComponentInstance _Nonnull);
    OSStatus (* _Nonnull Close)(void * _Nonnull);
    AudioComponentMethod _Nullable (* _Nonnull Lookup)(SInt16);
    void * _Nullable reserved;
};
typedef struct AudioComponentPlugInInterface AudioComponentPlugInInterface;
/// Makes the plug-in's side of a new instance.
typedef AudioComponentPlugInInterface * _Nullable (*AudioComponentFactoryFunction)(const AudioComponentDescription * _Nonnull);
/// The next component that fits a description, starting after another one.
extern AudioComponent _Nullable AudioComponentFindNext(AudioComponent _Nullable inComponent, const AudioComponentDescription * _Nonnull inDesc) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// How many components fit a description.
extern UInt32 AudioComponentCount(const AudioComponentDescription * _Nonnull inDesc) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// The name of a component, with its maker before a colon. The caller releases it.
extern OSStatus AudioComponentCopyName(AudioComponent _Nonnull inComponent, CFStringRef _Nullable * _Nonnull outName) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// What kind of component it is.
extern OSStatus AudioComponentGetDescription(AudioComponent _Nonnull inComponent, AudioComponentDescription * _Nonnull outDesc) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// The version: major in the upper half, then minor and fix.
extern OSStatus AudioComponentGetVersion(AudioComponent _Nonnull inComponent, UInt32 * _Nonnull outVersion) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
#ifdef __OBJC__
@class NSImage;
extern NSImage * _Nullable AudioComponentGetIcon(AudioComponent _Nonnull comp) API_DEPRECATED("No longer supported.", macos(10.11, 11.0)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
/// Makes an instance of a component.
extern OSStatus AudioComponentInstanceNew(AudioComponent _Nonnull inComponent, AudioComponentInstance _Nullable * _Nonnull outInstance) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// Makes an instance and hands it to a block, which may be called later.
extern void AudioComponentInstantiate(AudioComponent _Nonnull inComponent, AudioComponentInstantiationOptions inOptions, void (^ _Nonnull inCompletionHandler)(AudioComponentInstance _Nullable, OSStatus)) API_AVAILABLE(macos(10.11), ios(9.0), watchos(2.0), tvos(9.0));
/// Gets rid of an instance.
extern OSStatus AudioComponentInstanceDispose(AudioComponentInstance _Nonnull inInstance) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// The component that an instance was made from.
extern AudioComponent _Nonnull AudioComponentInstanceGetComponent(AudioComponentInstance _Nonnull inInstance) API_AVAILABLE(macos(10.6), ios(2.0), watchos(2.0), tvos(9.0));
/// Whether an instance has the function of some number.
extern Boolean AudioComponentInstanceCanDo(AudioComponentInstance _Nonnull inInstance, SInt16 inSelectorID) API_AVAILABLE(macos(10.6), ios(3.0), watchos(2.0), tvos(9.0));
/// Adds a component of the program's own, for the program alone.
extern AudioComponent _Nonnull AudioComponentRegister(const AudioComponentDescription * _Nonnull inDesc, CFStringRef _Nonnull inName, UInt32 inVersion, AudioComponentFactoryFunction _Nonnull inFactory) API_AVAILABLE(macos(10.7), ios(5.0), watchos(2.0), tvos(9.0));
/// What a component starts with: its buses and their channels. The caller releases it.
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

/// Whether an instance can be made of a component and get ready.
extern OSStatus AudioComponentValidate(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable inValidationParameters, AudioComponentValidationResult * _Nonnull outValidationResult) API_AVAILABLE(macos(10.7), ios(16.0)) API_UNAVAILABLE(watchos, tvos);
/// As AudioComponentValidate, but hands the outcome to a block.
extern OSStatus AudioComponentValidateWithResults(AudioComponent _Nonnull inComponent, CFDictionaryRef _Nullable inValidationParameters, void (^ _Nonnull inCompletionHandler)(AudioComponentValidationResult, CFDictionaryRef _Nonnull)) API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos);

#define kAudioComponentValidationParameter_TimeOut "TimeOut"
#define kAudioComponentValidationParameter_ForceValidation "ForceValidation"
#define kAudioComponentValidationParameter_LoadOutOfProcess "LoadOutOfProcess"

#ifdef __cplusplus
}
#endif
