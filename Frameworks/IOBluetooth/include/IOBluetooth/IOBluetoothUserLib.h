#pragma once
#include <os/availability.h>
#include <IOKit/IOKitLib.h>
#include <CoreFoundation/CFMachPort.h>
#include <IOBluetooth/Bluetooth.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

struct OpaqueIOBluetoothObjectRef;
/// An object of this framework, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothObjectRef;
/// A device, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothDeviceRef;
/// A channel, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothL2CAPChannelRef;
/// A serial channel, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothRFCOMMChannelRef;
/// A service, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothSDPServiceRecordRef;
/// A service's identifier, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothSDPUUIDRef;
/// A value in a service record, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothSDPDataElementRef;
/// What keeps a callback registered, for C.
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothUserNotificationRef;
/// A number for an object.
typedef unsigned long IOBluetoothObjectID;

#define kIOBluetoothObjectIDNULL ((IOBluetoothObjectID)0)

/// How to look for devices.
typedef UInt32 IOBluetoothDeviceSearchOptions;

/// How to look for devices.
enum IOBluetoothDeviceSearchOptionsBits {
    /// Nothing special.
    kSearchOptionsNone = 0L,
    /// Look again, even if devices are known.
    kSearchOptionsAlwaysStartInquiry = (1L << 0),
    /// Forget the devices that are known.
    kSearchOptionsDiscardCachedResults = (1L << 1)
};

/// A device to look for.
struct IOBluetoothDeviceSearchDeviceAttributes {
    /// The address.
    BluetoothDeviceAddress address;
    /// The name.
    BluetoothDeviceName name;
    /// The kinds of services it has.
    BluetoothServiceClassMajor serviceClassMajor;
    /// What kind of device it is.
    BluetoothDeviceClassMajor deviceClassMajor;
    /// Which closer kind of device it is.
    BluetoothDeviceClassMinor deviceClassMinor;
};
typedef struct IOBluetoothDeviceSearchDeviceAttributes IOBluetoothDeviceSearchDeviceAttributes;

/// How to look for devices.
struct IOBluetoothDeviceSearchAttributes {
    /// How to look.
    IOBluetoothDeviceSearchOptions options;
    /// How many devices to find, or 0 for all.
    IOItemCount maxResults;
    /// How many kinds of devices are listed.
    IOItemCount deviceAttributeCount;
    /// The devices to look for.
    IOBluetoothDeviceSearchDeviceAttributes *attributeList;
};
typedef struct IOBluetoothDeviceSearchAttributes IOBluetoothDeviceSearchAttributes;
/// Which devices to look for.
typedef UInt32 IOBluetoothDeviceSearchTypes;

/// Which devices to look for.
enum IOBluetoothDeviceSearchTypesBits {
    /// Classic devices.
    kIOBluetoothDeviceSearchClassic = 1,
    /// Low energy devices.
    kIOBluetoothDeviceSearchLE = 2
};
/// Leaves a keyboard or mouse alone.
API_UNAVAILABLE(ios, watchos, tvos) extern void IOBluetoothIgnoreHIDDevice(IOBluetoothDeviceRef device);
/// No longer leaves a keyboard or mouse alone.
API_UNAVAILABLE(ios, watchos, tvos) extern void IOBluetoothRemoveIgnoredHIDDevice(IOBluetoothDeviceRef device);

/// Who opened a channel.
enum IOBluetoothUserNotificationChannelDirection {
    /// Whoever opened the channel.
    kIOBluetoothUserNotificationChannelDirectionAny = 0,
    /// The other device opened the channel.
    kIOBluetoothUserNotificationChannelDirectionIncoming = 1,
    /// This device opened the channel.
    kIOBluetoothUserNotificationChannelDirectionOutgoing = 2
};
typedef enum IOBluetoothUserNotificationChannelDirection IOBluetoothUserNotificationChannelDirection;
/// Called when something has happened to an object.
typedef void (*IOBluetoothUserNotificationCallback)(void *, IOBluetoothUserNotificationRef, IOBluetoothObjectRef);
/// Stops calling.
API_UNAVAILABLE(ios, watchos, tvos) void IOBluetoothUserNotificationUnregister(IOBluetoothUserNotificationRef notificationRef);
/// Has a function called when a channel closes.
API_UNAVAILABLE(ios, watchos, tvos) IOBluetoothUserNotificationRef IOBluetoothL2CAPChannelRegisterForChannelCloseNotification(IOBluetoothL2CAPChannelRef channel, IOBluetoothUserNotificationCallback callback, void *inRefCon);
/// Makes a device an audio device.
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothAddSCOAudioDevice(IOBluetoothDeviceRef device, CFDictionaryRef configDict) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
/// Makes a device no longer an audio device.
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothRemoveSCOAudioDevice(IOBluetoothDeviceRef device) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
