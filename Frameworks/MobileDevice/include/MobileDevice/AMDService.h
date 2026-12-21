#ifndef MOBILEDEVICE_AMDSERVICE_H
#define MOBILEDEVICE_AMDSERVICE_H

#include <MobileDevice/AMDevice.h>
#include <sys/types.h>

CF_IMPLICIT_BRIDGING_ENABLED
CF_EXTERN_C_BEGIN
CF_ASSUME_NONNULL_BEGIN

/** A connection to a service that was started on a device. */
typedef const struct __AMDServiceConnection *AMDServiceConnectionRef;

/**
 * Starts a service on the device (such as "com.apple.afc" or
 * "com.apple.mobile.notification_proxy") and connects to it. The device needs
 * a session. The options are ignored. The caller releases the connection.
 */
CF_EXPORT int AMDeviceSecureStartService(AMDeviceRef device, CFStringRef service, CFDictionaryRef _Nullable options,
                                         AMDServiceConnectionRef _Nullable *_Nonnull connection);

/** Sends all the bytes; returns how many went, or -1. */
CF_EXPORT ssize_t AMDServiceConnectionSend(AMDServiceConnectionRef connection, const void *bytes, size_t length);

/** Waits up to 30 seconds for bytes; returns how many came, 0 on a timeout, or -1. */
CF_EXPORT ssize_t AMDServiceConnectionReceive(AMDServiceConnectionRef connection, void *buffer, size_t length);

/** Closes the connection. */
CF_EXPORT void AMDServiceConnectionInvalidate(AMDServiceConnectionRef connection);

/**
 * A socket descriptor on which the connection's bytes can be read and
 * written, or -1. The framework moves the bytes between it and the service.
 */
CF_EXPORT int AMDServiceConnectionGetSocket(AMDServiceConnectionRef connection);

/** The connection's secure context; always null, as the secure layer is below the descriptor. */
CF_EXPORT CFTypeRef _Nullable AMDServiceConnectionGetSecureIOContext(AMDServiceConnectionRef connection);

/** Called with the name of a notification that the device posted. */
typedef void (*AMDNotificationRelayCallback)(CFStringRef name, void *_Nullable context);

/**
 * Starts reading a notification proxy connection on a thread of the
 * framework, calling back for each notification the device relays.
 */
CF_EXPORT int AMDSecureListenForNotifications(AMDServiceConnectionRef connection, AMDNotificationRelayCallback callback,
                                              void *_Nullable context, intptr_t reserved);

/** Asks the device to relay a notification when it is posted. */
CF_EXPORT int AMDSecureObserveNotification(AMDServiceConnectionRef connection, CFStringRef name);

/** Posts a notification to the device. */
CF_EXPORT int AMDSecurePostNotification(AMDServiceConnectionRef connection, CFStringRef name, intptr_t reserved);

CF_ASSUME_NONNULL_END
CF_EXTERN_C_END
CF_IMPLICIT_BRIDGING_DISABLED

#endif
