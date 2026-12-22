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
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothObjectRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothDeviceRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothL2CAPChannelRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothRFCOMMChannelRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothSDPServiceRecordRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothSDPUUIDRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothSDPDataElementRef;
typedef struct OpaqueIOBluetoothObjectRef *IOBluetoothUserNotificationRef;
typedef unsigned long IOBluetoothObjectID;

#define kIOBluetoothObjectIDNULL ((IOBluetoothObjectID)0)

typedef UInt32 IOBluetoothDeviceSearchOptions;

enum IOBluetoothDeviceSearchOptionsBits {
    kSearchOptionsNone = 0L,
    kSearchOptionsAlwaysStartInquiry = (1L << 0),
    kSearchOptionsDiscardCachedResults = (1L << 1)
};

struct IOBluetoothDeviceSearchDeviceAttributes {
    BluetoothDeviceAddress address;
    BluetoothDeviceName name;
    BluetoothServiceClassMajor serviceClassMajor;
    BluetoothDeviceClassMajor deviceClassMajor;
    BluetoothDeviceClassMinor deviceClassMinor;
};
typedef struct IOBluetoothDeviceSearchDeviceAttributes IOBluetoothDeviceSearchDeviceAttributes;

struct IOBluetoothDeviceSearchAttributes {
    IOBluetoothDeviceSearchOptions options;
    IOItemCount maxResults;
    IOItemCount deviceAttributeCount;
    IOBluetoothDeviceSearchDeviceAttributes *attributeList;
};
typedef struct IOBluetoothDeviceSearchAttributes IOBluetoothDeviceSearchAttributes;
typedef UInt32 IOBluetoothDeviceSearchTypes;

enum IOBluetoothDeviceSearchTypesBits {
    kIOBluetoothDeviceSearchClassic = 1,
    kIOBluetoothDeviceSearchLE = 2
};
API_UNAVAILABLE(ios, watchos, tvos) extern void IOBluetoothIgnoreHIDDevice(IOBluetoothDeviceRef device);
API_UNAVAILABLE(ios, watchos, tvos) extern void IOBluetoothRemoveIgnoredHIDDevice(IOBluetoothDeviceRef device);

enum IOBluetoothUserNotificationChannelDirection {
    kIOBluetoothUserNotificationChannelDirectionAny = 0,
    kIOBluetoothUserNotificationChannelDirectionIncoming = 1,
    kIOBluetoothUserNotificationChannelDirectionOutgoing = 2
};
typedef enum IOBluetoothUserNotificationChannelDirection IOBluetoothUserNotificationChannelDirection;
typedef void (*IOBluetoothUserNotificationCallback)(void *, IOBluetoothUserNotificationRef, IOBluetoothObjectRef);
API_UNAVAILABLE(ios, watchos, tvos) void IOBluetoothUserNotificationUnregister(IOBluetoothUserNotificationRef notificationRef);
API_UNAVAILABLE(ios, watchos, tvos) IOBluetoothUserNotificationRef IOBluetoothL2CAPChannelRegisterForChannelCloseNotification(IOBluetoothL2CAPChannelRef channel, IOBluetoothUserNotificationCallback callback, void *inRefCon);
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothAddSCOAudioDevice(IOBluetoothDeviceRef device, CFDictionaryRef configDict) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
API_UNAVAILABLE(ios, watchos, tvos) extern IOReturn IOBluetoothRemoveSCOAudioDevice(IOBluetoothDeviceRef device) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
