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

/// A connection to the power management, which the caller closes with `IOServiceClose`.
io_connect_t IOPMFindPowerManagement(mach_port_t master_device_port);
/// Changes how soon the machine saves power. Programs may not do so here.
IOReturn IOPMSetAggressiveness(io_connect_t fb, unsigned long type, unsigned long aggressiveness);
/// How soon the machine saves power, by kind.
IOReturn IOPMGetAggressiveness(io_connect_t fb, unsigned long type, unsigned long *aggressiveness);
/// Whether the machine can sleep at the request of a program. It can't here.
boolean_t IOPMSleepEnabled(void);
/// Puts the machine to sleep. Programs may not do so here.
IOReturn IOPMSleepSystem(io_connect_t fb);
/// An earlier way to ask for the batteries. `IOPSCopyPowerSourcesInfo` tells of them.
IOReturn IOPMCopyBatteryInfo(mach_port_t masterPort, CFArrayRef *info);
/// Calls the program with the power changes of a driver.
io_connect_t IORegisterApp(void *refcon, io_service_t theDriver, IONotificationPortRef *thePortRef, IOServiceInterestCallback callback, io_object_t *notifier) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
/// Calls the program when the machine is about to sleep, and when it has woken.
io_connect_t IORegisterForSystemPower(void *refcon, IONotificationPortRef *thePortRef, IOServiceInterestCallback callback, io_object_t *notifier);
/// Ends what `IORegisterApp` began.
IOReturn IODeregisterApp(io_object_t *notifier);
/// Ends what `IORegisterForSystemPower` began, and sets the notification to 0.
IOReturn IODeregisterForSystemPower(io_object_t *notifier);
/// Tells the machine that the program is ready for it to sleep.
IOReturn IOAllowPowerChange(io_connect_t kernelPort, intptr_t notificationID);
/// Asks the machine not to sleep because it is idle.
IOReturn IOCancelPowerChange(io_connect_t kernelPort, intptr_t notificationID);
/// Has the machine wake or sleep at a time. Programs may not do so here.
IOReturn IOPMSchedulePowerEvent(CFDateRef time_to_wake, CFStringRef my_id, CFStringRef type);
/// Takes back what `IOPMSchedulePowerEvent` arranged.
IOReturn IOPMCancelScheduledPowerEvent(CFDateRef time_to_wake, CFStringRef my_id, CFStringRef type);
/// The times that are arranged.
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
/// Keeps the machine from something, with words for the user and a time after which it ends.
IOReturn IOPMAssertionCreateWithDescription(CFStringRef AssertionType, CFStringRef Name, CFStringRef Details, CFStringRef HumanReadableReason, CFStringRef LocalizationBundlePath, CFTimeInterval Timeout, CFStringRef TimeoutAction, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.7));
/// Keeps the machine from something, as a dictionary describes it. That has to have a type and a name.
IOReturn IOPMAssertionCreateWithProperties(CFDictionaryRef AssertionProperties, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.7));
/// Says that the user is there, which turns the display on.
IOReturn IOPMAssertionDeclareUserActivity(CFStringRef AssertionName, IOPMUserActiveType userType, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.7));
/// Says that another machine uses this one, which keeps it awake for a minute.
IOReturn IOPMDeclareNetworkClientActivity(CFStringRef AssertionName, IOPMAssertionID *AssertionID) API_AVAILABLE(macos(10.9));
/// Adds one use of an assertion.
void IOPMAssertionRetain(IOPMAssertionID theAssertion) API_AVAILABLE(macos(10.7));
/// Gives up one use of an assertion. After the last it ends.
IOReturn IOPMAssertionRelease(IOPMAssertionID AssertionID) API_AVAILABLE(macos(10.7));
/// What there is to know of an assertion, or null.
CFDictionaryRef IOPMAssertionCopyProperties(IOPMAssertionID theAssertion) API_AVAILABLE(macos(10.7));
/// Changes one property of an assertion.
IOReturn IOPMAssertionSetProperty(IOPMAssertionID theAssertion, CFStringRef theProperty, CFTypeRef theValue) API_AVAILABLE(macos(10.7));
/// The assertions there are, by the numbers of the processes. Those of other processes aren't known here.
IOReturn IOPMCopyAssertionsByProcess(CFDictionaryRef *AssertionsByPID) API_AVAILABLE(macos(10.7));
/// For every type whether there is an assertion of it.
IOReturn IOPMCopyAssertionsStatus(CFDictionaryRef *AssertionsStatus) API_AVAILABLE(macos(10.7));
/// Keeps the machine from something, without a name for it.
IOReturn IOPMAssertionCreate(CFStringRef AssertionType, IOPMAssertionLevel AssertionLevel, IOPMAssertionID *AssertionID) API_DEPRECATED("No longer supported.", macos(10.5, 10.6));
/// Keeps the machine from something, such as sleep while it is idle, until the assertion is released.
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

/// Whether it is a good time for work that can wait.
IOSystemLoadAdvisoryLevel IOGetSystemLoadAdvisory(void);
/// What the answer of `IOGetSystemLoadAdvisory` comes from.
CFDictionaryRef IOCopySystemLoadAdvisoryDetailed(void);

#define kIOPMCPUPowerNotificationKey "com.apple.system.power.CPU"
#define kIOPMThermalWarningNotificationKey "com.apple.system.power.thermal_warning"

/// How the processors are limited. Nothing is known of that here.
IOReturn IOPMCopyCPUPowerStatus(CFDictionaryRef *cpuPowerStatus);
/// Whether the machine is too warm. Nothing is known of that here.
IOReturn IOPMGetThermalWarningLevel(uint32_t *thermalLevel);

#ifdef __cplusplus
}
#endif
