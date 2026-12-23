#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#include <CoreServices/CoreServices.h>
#include <Carbon/Carbon.h>
#include <AudioToolbox/AUComponent.h>

typedef ComponentInstance AudioUnitCarbonView;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : UInt32 {
    kAudioUnitCarbonViewComponentType = 'auvw',
    kAUCarbonViewSubType_Generic = 'gnrc'
};
#else

enum {
    kAudioUnitCarbonViewComponentType = 'auvw',
    kAUCarbonViewSubType_Generic = 'gnrc'
};
#endif

enum {
    kAudioUnitCarbonViewEvent_MouseDownInControl = 0,
    kAudioUnitCarbonViewEvent_MouseUpInControl = 1
};
typedef SInt32 AudioUnitCarbonViewEventID;

enum {
    kAudioUnitCarbonViewRange = 768,
    kAudioUnitCarbonViewCreateSelect = 769,
    kAudioUnitCarbonViewSetEventListenerSelect = 770
};

#ifdef __cplusplus
}
#endif
#endif
