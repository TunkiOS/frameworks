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

IOPSLowBatteryWarningLevel IOPSGetBatteryWarningLevel(void);

#define kIOPSNotifyTimeRemaining "com.apple.system.powersources.timeremaining"
#define kIOPSTimeRemainingNotificationKey kIOPSNotifyTimeRemaining
#define kIOPSNotifyPowerSource "com.apple.system.powersources.source"
#define kIOPSNotifyAttach "com.apple.system.powersources.attach"
#define kIOPSNotifyAnyPowerSource "com.apple.system.powersources"
#define kIOPMUPSPowerKey "UPS Power"
#define kIOPMBatteryPowerKey "Battery Power"
#define kIOPMACPowerKey "AC Power"

CFTimeInterval IOPSGetTimeRemainingEstimate(void);
typedef void (*IOPowerSourceCallbackType)(void *);
CFTypeRef IOPSCopyPowerSourcesInfo(void);
CFArrayRef IOPSCopyPowerSourcesList(CFTypeRef blob);
CFDictionaryRef IOPSGetPowerSourceDescription(CFTypeRef blob, CFTypeRef ps);
CFStringRef IOPSGetProvidingPowerSourceType(CFTypeRef snapshot);
CFRunLoopSourceRef IOPSNotificationCreateRunLoopSource(IOPowerSourceCallbackType callback, void *context);
CFRunLoopSourceRef IOPSCreateLimitedPowerNotification(IOPowerSourceCallbackType callback, void *context) API_AVAILABLE(macos(10.9));
CFDictionaryRef IOPSCopyExternalPowerAdapterDetails(void);

#ifdef __cplusplus
}
#endif
