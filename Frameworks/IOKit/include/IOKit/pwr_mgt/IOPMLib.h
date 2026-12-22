#pragma once
#include <os/availability.h>
#include <CoreFoundation/CFArray.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/pwr_mgt/IOPMLibDefs.h>
#include <IOKit/pwr_mgt/IOPMKeys.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

io_connect_t IOPMFindPowerManagement(mach_port_t master_device_port);
IOReturn IOPMSetAggressiveness(io_connect_t fb, unsigned long type, unsigned long aggressiveness);
IOReturn IOPMGetAggressiveness(io_connect_t fb, unsigned long type, unsigned long *aggressiveness);
boolean_t IOPMSleepEnabled(void);
IOReturn IOPMSleepSystem(io_connect_t fb);
IOReturn IOPMCopyBatteryInfo(mach_port_t masterPort, CFArrayRef *info);
io_connect_t IORegisterApp(void *refcon, io_service_t theDriver, IONotificationPortRef *thePortRef, IOServiceInterestCallback callback, io_object_t *notifier) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
io_connect_t IORegisterForSystemPower(void *refcon, IONotificationPortRef *thePortRef, IOServiceInterestCallback callback, io_object_t *notifier);
IOReturn IODeregisterApp(io_object_t *notifier);
IOReturn IODeregisterForSystemPower(io_object_t *notifier);
IOReturn IOAllowPowerChange(io_connect_t kernelPort, intptr_t notificationID);
IOReturn IOCancelPowerChange(io_connect_t kernelPort, intptr_t notificationID);
IOReturn IOPMSchedulePowerEvent(CFDateRef time_to_wake, CFStringRef my_id, CFStringRef type);
IOReturn IOPMCancelScheduledPowerEvent(CFDateRef time_to_wake, CFStringRef my_id, CFStringRef type);
CFArrayRef IOPMCopyScheduledPowerEvents(void);

#define kIOPMAssertPreventUserIdleSystemSleep CFSTR("PreventUserIdleSystemSleep")
#define kIOPMAssertPreventUserIdleDisplaySleep CFSTR("PreventUserIdleDisplaySleep")
#define kIOPMAssertPreventDiskIdle CFSTR("PreventDiskIdle")
#define kIOPMAssertNetworkClientActive CFSTR("NetworkClientActive")

typedef uint32_t IOPMAssertionID;

enum {
    kIOPMNullAssertionID = 0
};
typedef uint32_t IOPMAssertionLevel;

enum {
    kIOPMAssertionLevelOff = 0,
    kIOPMAssertionLevelOn = 255
};

typedef enum {
    kIOPMUserActiveLocal,
    kIOPMUserActiveRemote
} IOPMUserActiveType;
IOReturn IOPMAssertionCreateWithDescription(CFStringRef AssertionType, CFStringRef Name, CFStringRef Details, CFStringRef HumanReadableReason, CFStringRef LocalizationBundlePath, CFTimeInterval Timeout, CFStringRef TimeoutAction, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.7));
IOReturn IOPMAssertionCreateWithProperties(CFDictionaryRef AssertionProperties, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.7));
IOReturn IOPMAssertionDeclareUserActivity(CFStringRef AssertionName, IOPMUserActiveType userType, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.7));
IOReturn IOPMDeclareNetworkClientActivity(CFStringRef AssertionName, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.9));
void IOPMAssertionRetain(IOPMAssertionID theAssertion) API_AVAILABLE(macos(10.7));
IOReturn IOPMAssertionRelease(IOPMAssertionID AssertionID) API_AVAILABLE(macos(10.7));
CFDictionaryRef IOPMAssertionCopyProperties(IOPMAssertionID theAssertion) API_AVAILABLE(macos(10.7));
IOReturn IOPMAssertionSetProperty(IOPMAssertionID theAssertion, CFStringRef theProperty, CFTypeRef theValue) API_AVAILABLE(macos(10.7));
IOReturn IOPMCopyAssertionsByProcess(CFDictionaryRef *AssertionsByPID) API_AVAILABLE(macos(10.7));
IOReturn IOPMCopyAssertionsStatus(CFDictionaryRef *AssertionsStatus) API_AVAILABLE(macos(10.7));
IOReturn IOPMAssertionCreate(CFStringRef AssertionType, IOPMAssertionLevel AssertionLevel, IOPMAssertionID *AssertionID) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
IOReturn IOPMAssertionCreateWithName(CFStringRef AssertionType, IOPMAssertionLevel AssertionLevel, CFStringRef AssertionName, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.6));

#define kIOPMAssertionTimeoutKey CFSTR("TimeoutSeconds")
#define kIOPMAssertionTimeoutActionKey CFSTR("TimeoutAction")
#define kIOPMAssertionTimeoutActionLog CFSTR("TimeoutActionLog")
#define kIOPMAssertionTimeoutActionTurnOff CFSTR("TimeoutActionTurnOff")
#define kIOPMAssertionTimeoutActionRelease CFSTR("TimeoutActionRelease")
#define kIOPMAssertionRetainCountKey CFSTR("RetainCount")
#define kIOPMAssertionNameKey CFSTR("AssertName")
#define kIOPMAssertionDetailsKey CFSTR("Details")
#define kIOPMAssertionHumanReadableReasonKey CFSTR("HumanReadableReason")
#define kIOPMAssertionLocalizationBundlePathKey CFSTR("BundlePath")
#define kIOPMAssertionFrameworkIDKey CFSTR("FrameworkBundleID")
#define kIOPMAssertionPlugInIDKey CFSTR("PlugInBundleID")
#define kIOPMAssertionTypeKey CFSTR("AssertType")
#define kIOPMAssertionLevelKey CFSTR("AssertLevel")
#define kIOPMAssertionTypePreventUserIdleSystemSleep kIOPMAssertPreventUserIdleSystemSleep
#define kIOPMAssertionTypePreventUserIdleDisplaySleep kIOPMAssertPreventUserIdleDisplaySleep
#define kIOPMAssertionTypePreventSystemSleep CFSTR("PreventSystemSleep")
#define kIOPMAssertionTypeNoIdleSleep CFSTR("NoIdleSleepAssertion")
#define kIOPMAssertionTypeNoDisplaySleep CFSTR("NoDisplaySleepAssertion")
#define kIOSystemLoadAdvisoryNotifyName "com.apple.system.powermanagement.SystemLoadAdvisory"

typedef int IOSystemLoadAdvisoryLevel;

enum {
    kIOSystemLoadAdvisoryLevelBad = 1,
    kIOSystemLoadAdvisoryLevelOK = 2,
    kIOSystemLoadAdvisoryLevelGreat = 3
};

#define kIOSystemLoadAdvisoryUserLevelKey CFSTR("UserLevel")
#define kIOSystemLoadAdvisoryBatteryLevelKey CFSTR("BatteryLevel")
#define kIOSystemLoadAdvisoryThermalLevelKey CFSTR("ThermalLevel")
#define kIOSystemLoadAdvisoryCombinedLevelKey CFSTR("CombinedLevel")

IOSystemLoadAdvisoryLevel IOGetSystemLoadAdvisory(void);
CFDictionaryRef IOCopySystemLoadAdvisoryDetailed(void);

#define kIOPMCPUPowerNotificationKey "com.apple.system.power.CPU"
#define kIOPMThermalWarningNotificationKey "com.apple.system.power.thermal_warning"

IOReturn IOPMCopyCPUPowerStatus(CFDictionaryRef *cpuPowerStatus);
IOReturn IOPMGetThermalWarningLevel(uint32_t *thermalLevel);

#ifdef __cplusplus
}
#endif
