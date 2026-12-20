#ifndef MOBILEWIFI_MANAGER_CLIENT_H
#define MOBILEWIFI_MANAGER_CLIENT_H

#include <CoreFoundation/CoreFoundation.h>

CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** A connection to the Wi-Fi service. It owns the devices it hands out. */
typedef const struct __WiFiManagerClient *WiFiManagerClientRef;

/**
 * Makes a manager. `flags` selects options and is zero for the defaults.
 * Returns an object the caller releases with `CFRelease`, or null when the
 * platform has no Wi-Fi.
 */
CF_EXPORT WiFiManagerClientRef _Nullable WiFiManagerClientCreate(CFAllocatorRef _Nullable allocator, int flags);

/**
 * Asks for the manager's callbacks, and those of its devices, to be
 * delivered on a run loop in a mode. A manager can be scheduled on several
 * run loops; a callback runs on the first one it was scheduled on.
 */
CF_EXPORT void WiFiManagerClientScheduleWithRunLoop(WiFiManagerClientRef manager, CFRunLoopRef runLoop, CFStringRef mode);

/** Undoes `WiFiManagerClientScheduleWithRunLoop` for one run loop and mode. */
CF_EXPORT void WiFiManagerClientUnscheduleFromRunLoop(WiFiManagerClientRef manager, CFRunLoopRef runLoop, CFStringRef mode);

/**
 * The manager's Wi-Fi devices, as an array of device references that the
 * caller releases. The manager keeps each device alive, so a device taken
 * from the array stays valid as long as the manager does.
 */
CF_EXPORT CFArrayRef _Nullable WiFiManagerClientCopyDevices(WiFiManagerClientRef manager);

/**
 * The networks the system has saved, as an array of network references that
 * the caller releases. The array is empty when the platform keeps none.
 */
CF_EXPORT CFArrayRef _Nullable WiFiManagerClientCopyNetworks(WiFiManagerClientRef manager);

/** Switches the radio of every device on or off. Returns true when it did. */
CF_EXPORT Boolean WiFiManagerClientSetPower(WiFiManagerClientRef manager, Boolean on);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED

#endif
