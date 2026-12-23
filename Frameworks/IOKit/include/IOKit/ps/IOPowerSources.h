#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>

#define kIOPSNotifyLowBattery "com.apple.system.powersources.lowbattery"

typedef enum {
    kIOPSLowBatteryWarningNone = 1,
    kIOPSLowBatteryWarningEarly = 2,
    kIOPSLowBatteryWarningFinal = 3
} IOPSLowBatteryWarningLevel;

#ifdef __cplusplus
extern "C" {
#endif

/// Whether the battery is low enough for a warning.
IOPSLowBatteryWarningLevel IOPSGetBatteryWarningLevel(void);

#define kIOPSNotifyTimeRemaining "com.apple.system.powersources.timeremaining"
#define kIOPSTimeRemainingNotificationKey kIOPSNotifyTimeRemaining
#define kIOPSNotifyPowerSource "com.apple.system.powersources.source"
#define kIOPSNotifyAttach "com.apple.system.powersources.attach"
#define kIOPSNotifyAnyPowerSource "com.apple.system.powersources"
#define kIOPMUPSPowerKey "UPS Power"
#define kIOPMBatteryPowerKey "Battery Power"
#define kIOPMACPowerKey "AC Power"

/// How many seconds the battery will last, or a negative number that says why that isn't known.
CFTimeInterval IOPSGetTimeRemainingEstimate(void);
typedef void (*IOPowerSourceCallbackType)(void *);
/// What there is to know of the power sources, for the functions below.
CFTypeRef IOPSCopyPowerSourcesInfo(void);
/// The power sources, each for `IOPSGetPowerSourceDescription`.
CFArrayRef IOPSCopyPowerSourcesList(CFTypeRef blob);
/// The description of a power source, which belongs to the first argument.
CFDictionaryRef IOPSGetPowerSourceDescription(CFTypeRef blob, CFTypeRef ps);
/// Where the machine has its power from.
CFStringRef IOPSGetProvidingPowerSourceType(CFTypeRef snapshot);
/// A source that calls the program when something about the power sources changes.
CFRunLoopSourceRef IOPSNotificationCreateRunLoopSource(IOPowerSourceCallbackType callback, void *context);
/// A source that calls the program when the machine goes over to a battery or back.
CFRunLoopSourceRef IOPSCreateLimitedPowerNotification(IOPowerSourceCallbackType callback, void *context) API_AVAILABLE(macos(10.9));
/// What is known of the power adapter. It is null here.
CFDictionaryRef IOPSCopyExternalPowerAdapterDetails(void);

#ifdef __cplusplus
}
#endif
