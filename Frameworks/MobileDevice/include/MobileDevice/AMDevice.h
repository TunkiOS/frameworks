#ifndef MOBILEDEVICE_AMDEVICE_H
#define MOBILEDEVICE_AMDEVICE_H

#include <CoreFoundation/CoreFoundation.h>
#include <stdint.h>

CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** A device the system has reported. Retain and release it like any Core Foundation object. */
typedef const struct __AMDevice *AMDeviceRef;

/** A subscription to device notifications, made by AMDeviceNotificationSubscribe. */
typedef const struct __AMDeviceNotification *AMDeviceNotificationRef;

/** Results of the functions that return an error number: zero is success. */
enum {
    kAMDSuccess = 0,
    kAMDUndefinedError = (int)0xE8000001,
    kAMDInvalidArgumentError = (int)0xE8000007,
    kAMDNotFoundError = (int)0xE8000008,
    kAMDNotConnectedError = (int)0xE800000B,
    kAMDTimeOutError = (int)0xE800000C,
    kAMDInvalidResponseError = (int)0xE8000013,
    kAMDGetProhibitedError = (int)0xE8000016,
    kAMDPasswordProtectedError = (int)0xE800001A,
    kAMDInvalidHostIDError = (int)0xE800001C,
    kAMDSessionInactiveError = (int)0xE800001E,
    kAMDMissingPairRecordError = (int)0xE8000025,
    kAMDStartServiceError = (int)0xE8000032,
    kAMDMuxError = (int)0xE8000035
};

/** The kind of a device notification. */
enum {
    ADNCI_MSG_CONNECTED = 1,
    ADNCI_MSG_DISCONNECTED = 2
};

/** What a notification callback is given. */
struct am_device_notification_callback_info {
    /** The device that was attached or removed. Owned by the framework. */
    AMDeviceRef dev;
    /** ADNCI_MSG_CONNECTED or ADNCI_MSG_DISCONNECTED. */
    uint32_t msg;
    /** The subscription that is calling. */
    AMDeviceNotificationRef subscription;
};

typedef void (*AMDeviceNotificationCallback)(const struct am_device_notification_callback_info *info, void *context);

/**
 * Subscribes to attach and detach events. The callback is called on the run
 * loop of the thread that subscribed, first for each device already attached.
 * The two integers are ignored. Fails (with an error number) when the
 * system's device multiplexer cannot be reached.
 */
CF_EXPORT int AMDeviceNotificationSubscribe(AMDeviceNotificationCallback callback, unsigned int unused0, unsigned int unused1,
                                            void *_Nullable context, AMDeviceNotificationRef _Nullable *_Nonnull notification);

/** Ends a subscription. */
CF_EXPORT int AMDeviceNotificationUnsubscribe(AMDeviceNotificationRef notification);

/** Opens the connection to the device that the other calls use. */
CF_EXPORT int AMDeviceConnect(AMDeviceRef device);

/** Closes the connection, and the session with it. */
CF_EXPORT int AMDeviceDisconnect(AMDeviceRef device);

/** Whether the device is still attached (1) or not (0). */
CF_EXPORT int AMDeviceIsValid(AMDeviceRef device);

/** Checks that this computer is paired with the device. */
CF_EXPORT int AMDeviceValidatePairing(AMDeviceRef device);

/** Pairs with the device; the options are ignored. */
CF_EXPORT int AMDevicePairWithOptions(AMDeviceRef device, CFDictionaryRef _Nullable options);

/** Removes the pairing. */
CF_EXPORT int AMDeviceUnpair(AMDeviceRef device);

/** Starts a session, which the services and the private values need. */
CF_EXPORT int AMDeviceStartSession(AMDeviceRef device);

/** Ends the session. */
CF_EXPORT int AMDeviceStopSession(AMDeviceRef device);

/** The device's unique identifier, which the caller releases. */
CF_EXPORT CFStringRef _Nullable AMDeviceCopyDeviceIdentifier(AMDeviceRef device);

/** A number that names the device to the multiplexer; 0 for a reference that is not a device. */
CF_EXPORT uint32_t AMDeviceGetConnectionID(AMDeviceRef device);

/** 1 for a device attached over USB, 2 over the network, 0 for a reference that is not a device. */
CF_EXPORT int AMDeviceGetInterfaceType(AMDeviceRef device);

/** The USB location of the device; 0 when it is not known. */
CF_EXPORT uint32_t AMDeviceUSBLocationID(AMDeviceRef device);

/** A value of the device by domain and key (either may be null), which the caller releases; null on failure. */
CF_EXPORT CFTypeRef _Nullable AMDeviceCopyValue(AMDeviceRef device, CFStringRef _Nullable domain, CFStringRef _Nullable key);

/** Like AMDeviceCopyValue; the error is always set to null. */
CF_EXPORT CFTypeRef _Nullable AMDeviceCopyValueWithError(AMDeviceRef device, CFStringRef _Nullable domain, CFStringRef _Nullable key,
                                                         CFErrorRef _Nullable *_Nullable error);

/** Sets a value of the device. */
CF_EXPORT int AMDeviceSetValue(AMDeviceRef device, CFStringRef _Nullable domain, CFStringRef _Nullable key, CFTypeRef value);

/** Removes a value of the device. */
CF_EXPORT int AMDeviceRemoveValue(AMDeviceRef device, CFStringRef _Nullable domain, CFStringRef _Nullable key);

/** A description of an error number, which the caller releases. */
CF_EXPORT CFStringRef _Nullable AMDCopyErrorText(int error);

/**
 * The applications installed on the device, as a dictionary of their records
 * by bundle identifier, which the caller releases. The options dictionary is
 * passed to the installation service as the query. Needs a session.
 */
CF_EXPORT int AMDeviceLookupApplications(AMDeviceRef device, CFDictionaryRef _Nullable options,
                                         CFDictionaryRef _Nullable *_Nonnull result);

/**
 * Takes a power assertion for the device. It is only an object that the
 * caller releases; the device is not told.
 */
CF_EXPORT int AMDevicePowerAssertionCreate(AMDeviceRef device, CFStringRef type, CFStringRef name, double timeout,
                                           CFStringRef _Nullable details, CFTypeRef _Nullable *_Nonnull assertion);

/** The wireless wake flags of the device; none are ever set. */
CF_EXPORT int AMDeviceGetWirelessBuddyFlags(AMDeviceRef device, uint32_t *flags);

/** Makes a wake-up token; always fails, as no token can be made. */
CF_EXPORT int AMDeviceCreateWakeupToken(AMDeviceRef device, CFDictionaryRef _Nullable options, CFDataRef _Nullable *_Nonnull token);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED

#endif
