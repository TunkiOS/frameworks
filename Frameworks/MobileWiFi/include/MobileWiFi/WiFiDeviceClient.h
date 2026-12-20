#ifndef MOBILEWIFI_DEVICE_CLIENT_H
#define MOBILEWIFI_DEVICE_CLIENT_H

#include <MobileWiFi/WiFiManagerClient.h>
#include <MobileWiFi/WiFiNetwork.h>

CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** One Wi-Fi interface, owned by its manager. */
typedef const struct __WiFiDeviceClient *WiFiDeviceClientRef;

/**
 * Called when a scan finishes, on the run loop the manager is scheduled on.
 * `networks` holds a network reference for each access point found, and is
 * null when `error` is not zero. The array is the callee's to keep only by
 * retaining it.
 */
typedef void (*WiFiDeviceScanCallback)(WiFiDeviceClientRef device, CFArrayRef _Nullable networks, int error, void *_Nullable context);

/**
 * Called when a join attempt finishes, on the run loop the manager is
 * scheduled on, with zero for `error` when the device joined.
 */
typedef void (*WiFiDeviceAssociateCallback)(WiFiDeviceClientRef device, WiFiNetworkRef network, int error, void *_Nullable context);

/** The interface's name, such as "en0". Owned by the device. */
CF_EXPORT CFStringRef _Nullable WiFiDeviceClientGetInterfaceName(WiFiDeviceClientRef device);

/** Whether the interface's radio is on. */
CF_EXPORT Boolean WiFiDeviceClientGetPower(WiFiDeviceClientRef device);

/**
 * The network the device is on, which the caller releases, or null when it
 * is on none.
 */
CF_EXPORT WiFiNetworkRef _Nullable WiFiDeviceClientCopyCurrentNetwork(WiFiDeviceClientRef device);

/**
 * Starts a scan. `options` may be null, or a dictionary with these keys:
 * "SCAN_MERGE" (a boolean: report one entry for each name, the strongest),
 * "SSID_STR" (a string: report only networks with that name) and
 * "SCAN_PHY_MODE" (a number selecting radio modes; accepted and ignored).
 * Returns zero when the scan started, in which case the callback runs once
 * when it finishes, and an error number otherwise. A device runs one scan at
 * a time.
 */
CF_EXPORT int WiFiDeviceClientScanAsync(WiFiDeviceClientRef device, CFDictionaryRef _Nullable options, WiFiDeviceScanCallback _Nullable callback, void *_Nullable context);

/** Abandons the scan in progress; its callback does not run. */
CF_EXPORT void WiFiDeviceClientScanCancel(WiFiDeviceClientRef device);

/**
 * Starts joining a network, using the password set on the network reference
 * when it needs one. Returns zero when the attempt started, in which case
 * the callback, if any, runs once when it finishes, and an error number
 * otherwise.
 */
CF_EXPORT int WiFiDeviceClientAssociateAsync(WiFiDeviceClientRef device, WiFiNetworkRef network, WiFiDeviceAssociateCallback _Nullable callback, void *_Nullable context);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED

#endif
