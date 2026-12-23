#pragma once
#include <os/availability.h>
#include <Availability.h>
#include <AudioToolbox/AudioUnit.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AudioUnitParameterID {
    kAUParameterListener_AnyParameter = 4294967295U
};
#else

enum {
    kAUParameterListener_AnyParameter = 4294967295U
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) AudioUnitEventType : UInt32;
typedef enum AudioUnitEventType AudioUnitEventType;

enum AudioUnitEventType : UInt32 {
    kAudioUnitEvent_ParameterValueChange = 0,
    kAudioUnitEvent_BeginParameterChangeGesture = 1,
    kAudioUnitEvent_EndParameterChangeGesture = 2,
    kAudioUnitEvent_PropertyChange = 3
};
#else
typedef UInt32 AudioUnitEventType;

enum {
    kAudioUnitEvent_ParameterValueChange = 0,
    kAudioUnitEvent_BeginParameterChangeGesture = 1,
    kAudioUnitEvent_EndParameterChangeGesture = 2,
    kAudioUnitEvent_PropertyChange = 3
};
#endif
struct AUListenerBase;
typedef struct AUListenerBase *AUParameterListenerRef;
typedef AUParameterListenerRef AUEventListenerRef;

/// What happened to a unit: a new value, or that somebody took hold of a parameter or let it go.
struct AudioUnitEvent {
    AudioUnitEventType mEventType;
    union {
        AudioUnitParameter mParameter;
        AudioUnitProperty mProperty;
    } mArgument;
};
typedef struct AudioUnitEvent AudioUnitEvent;
/// Gets the new value of a parameter.
typedef void (^AUParameterListenerBlock)(void * _Nullable, const AudioUnitParameter * _Nonnull, AudioUnitParameterValue);
/// Gets what happened to a unit.
typedef void (^AUEventListenerBlock)(void * _Nullable, const AudioUnitEvent * _Nonnull, UInt64, AudioUnitParameterValue);
/// Gets the new value of a parameter.
typedef void (*AUParameterListenerProc)(void * _Nullable, void * _Nullable, const AudioUnitParameter * _Nonnull, AudioUnitParameterValue);
/// Gets what happened to a unit.
typedef void (*AUEventListenerProc)(void * _Nullable, void * _Nullable, const AudioUnitEvent * _Nonnull, UInt64, AudioUnitParameterValue);
/// Makes a listener for parameters that calls a block on a dispatch queue.
extern OSStatus AUListenerCreateWithDispatchQueue(AUParameterListenerRef _Nullable * _Nonnull outListener, Float32 inNotificationInterval, dispatch_queue_t _Nonnull inDispatchQueue, AUParameterListenerBlock _Nonnull inBlock) API_AVAILABLE(macos(10.6), ios(6.0), watchos(2.0), tvos(9.0));
/// Makes a listener for parameters that calls a function on a run loop.
extern OSStatus AUListenerCreate(AUParameterListenerProc _Nonnull inProc, void * _Nonnull inUserData, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, Float32 inNotificationInterval, AUParameterListenerRef _Nullable * _Nonnull outListener) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// Gets rid of a listener.
extern OSStatus AUListenerDispose(AUParameterListenerRef _Nonnull inListener) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// Has a listener told of one more parameter.
extern OSStatus AUListenerAddParameter(AUParameterListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitParameter * _Nonnull inParameter) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// Stops telling a listener of a parameter.
extern OSStatus AUListenerRemoveParameter(AUParameterListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitParameter * _Nonnull inParameter) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// Sets a parameter, and tells all listeners but the one that did it.
extern OSStatus AUParameterSet(AUParameterListenerRef _Nullable inSendingListener, void * _Nullable inSendingObject, const AudioUnitParameter * _Nonnull inParameter, AudioUnitParameterValue inValue, UInt32 inBufferOffsetInFrames) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// Tells all listeners but one that a parameter has changed.
extern OSStatus AUParameterListenerNotify(AUParameterListenerRef _Nullable inSendingListener, void * _Nullable inSendingObject, const AudioUnitParameter * _Nonnull inParameter) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// Makes a listener for events that calls a block on a dispatch queue.
extern OSStatus AUEventListenerCreateWithDispatchQueue(AUEventListenerRef _Nullable * _Nonnull outListener, Float32 inNotificationInterval, Float32 inValueChangeGranularity, dispatch_queue_t _Nonnull inDispatchQueue, AUEventListenerBlock _Nonnull inBlock) API_AVAILABLE(macos(10.6), ios(6.0), watchos(2.0), tvos(9.0));
/// Makes a listener for events that calls a function on a run loop.
extern OSStatus AUEventListenerCreate(AUEventListenerProc _Nonnull inProc, void * _Nullable inUserData, CFRunLoopRef _Nullable inRunLoop, CFStringRef _Nullable inRunLoopMode, Float32 inNotificationInterval, Float32 inValueChangeGranularity, AUEventListenerRef _Nullable * _Nonnull outListener) API_AVAILABLE(macos(10.3), ios(6.0), watchos(2.0), tvos(9.0));
/// Has a listener told of one more kind of event.
extern OSStatus AUEventListenerAddEventType(AUEventListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitEvent * _Nonnull inEvent) API_AVAILABLE(macos(10.3), ios(6.0), watchos(2.0), tvos(9.0));
/// Stops telling a listener of a kind of event.
extern OSStatus AUEventListenerRemoveEventType(AUEventListenerRef _Nonnull inListener, void * _Nullable inObject, const AudioUnitEvent * _Nonnull inEvent) API_AVAILABLE(macos(10.3), ios(6.0), watchos(2.0), tvos(9.0));
/// Tells all listeners but one what happened.
extern OSStatus AUEventListenerNotify(AUEventListenerRef _Nullable inSendingListener, void * _Nullable inSendingObject, const AudioUnitEvent * _Nonnull inEvent) API_AVAILABLE(macos(10.3), ios(6.0), watchos(2.0), tvos(9.0));
/// The value of a parameter at a place of its slider, from 0 to 1.
extern AudioUnitParameterValue AUParameterValueFromLinear(Float32 inLinearValue, const AudioUnitParameter * _Nonnull inParameter) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// The place of a value on a parameter's slider, from 0 to 1.
extern Float32 AUParameterValueToLinear(AudioUnitParameterValue inParameterValue, const AudioUnitParameter * _Nonnull inParameter) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));
/// A value of a parameter as text with so many digits.
extern char * _Nonnull AUParameterFormatValue(Float64 inParameterValue, const AudioUnitParameter * _Nonnull inParameter, char * _Nonnull inTextBuffer, UInt32 inDigits) API_AVAILABLE(macos(10.2), ios(6.0), watchos(2.0), tvos(9.0));

#ifdef __cplusplus
}
#endif
